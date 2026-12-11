// 공지 보내기 (044)
//
// 알림을 보낼 길이 일정 알림(자동)과 봉사 도움 요청(043)뿐이었다.
// "302호 물이 안 나옵니다", "3조는 강당 앞으로" 같은 말은 전할 데가 없어
// 단톡방으로 나가고, 앱에만 등록하고 단톡방에 없는 사람에게는 닿지 않는다.

import { Router } from 'express';
import { sql } from '../db.js';
import { requireAuth, requireProgramAdmin, requireScope } from '../middleware/auth.js';
import { audienceMembers, pushToMembers } from '../services/fcm.js';
import { notifyProgramAdmins } from '../services/telegram.js';
import { audienceFromBody } from '../services/audience.js';
import { translateAnnouncement } from '../services/translate_api.js';
import { pickLanguage } from '../services/messages.js';

const router = Router();

const MAX_TITLE = 80;
const MAX_BODY = 1000;

function clean(v, max) {
  const s = typeof v === 'string' ? v.trim() : '';
  return s.length > max ? s.slice(0, max) : s;
}

// GET /announcements/mine — 나에게 온 공지 (참가자, 083)
//
// 푸시가 안 닿아도 여기서는 본다. 수양회 여럿에 등록했으면 다 모은다.
// **'/:programId' 보다 먼저 둔다** — 뒤에 두면 'mine' 이 수양회 id 로 잡힌다.
router.get('/mine', requireAuth, async (req, res) => {
  try {
    const rows = await sql`
      SELECT a.id, a.program_id, p.name AS program_name, a.title, a.body,
             a.title_i18n, a.body_i18n, a.sent_at, ar.read_at,
             a.is_special, ar.acked_at
      FROM announcement_recipients ar
      JOIN registrations r ON r.id = ar.registration_id
      JOIN announcements a ON a.id = ar.announcement_id
      JOIN programs p ON p.id = a.program_id
      WHERE r.user_id = ${req.user.userId}
        AND a.sent_at > NOW() - INTERVAL '120 days'
      ORDER BY a.sent_at DESC
      LIMIT 50
    `;
    res.json(rows);
  } catch (err) {
    console.error('내 공지 조회 오류:', err);
    res.status(500).json({ error: '서버 오류' });
  }
});

// POST /announcements/mine/read — 읽음 표시 (참가자, 083)
//
// ids 를 주면 그것만, 안 주면 나에게 온 것 전부. 남의 것은 건드리지 못한다 —
// 내 등록에 걸린 줄만 고친다.
router.post('/mine/read', requireAuth, async (req, res) => {
  const ids = Array.isArray(req.body?.ids)
    ? req.body.ids.filter((x) => typeof x === 'string' && x.length === 36)
    : null;
  try {
    const rows = ids
      ? await sql`
          UPDATE announcement_recipients ar SET read_at = NOW()
          FROM registrations r
          WHERE r.id = ar.registration_id AND r.user_id = ${req.user.userId}
            AND ar.read_at IS NULL AND ar.announcement_id = ANY(${ids}::uuid[])
          RETURNING ar.announcement_id
        `
      : await sql`
          UPDATE announcement_recipients ar SET read_at = NOW()
          FROM registrations r
          WHERE r.id = ar.registration_id AND r.user_id = ${req.user.userId}
            AND ar.read_at IS NULL
          RETURNING ar.announcement_id
        `;
    res.json({ marked: rows.length });
  } catch (err) {
    console.error('공지 읽음 표시 오류:', err);
    res.status(500).json({ error: '서버 오류' });
  }
});

// POST /announcements/mine/ack — 특별 메시지 확인 (참가자, 085)
//
// 확인은 읽음도 겸한다. 내 등록에 걸린 줄만 고친다.
router.post('/mine/ack', requireAuth, async (req, res) => {
  const id = typeof req.body?.id === 'string' && req.body.id.length === 36
    ? req.body.id
    : null;
  if (!id) return res.status(400).json({ error: '확인할 공지가 없습니다' });
  try {
    const rows = await sql`
      UPDATE announcement_recipients ar
         SET acked_at = COALESCE(ar.acked_at, NOW()),
             read_at = COALESCE(ar.read_at, NOW())
      FROM registrations r
      WHERE r.id = ar.registration_id AND r.user_id = ${req.user.userId}
        AND ar.announcement_id = ${id}::uuid
      RETURNING ar.announcement_id
    `;
    res.json({ acked: rows.length });
  } catch (err) {
    console.error('특별 메시지 확인 오류:', err);
    res.status(500).json({ error: '서버 오류' });
  }
});

// GET /announcements/:programId/countries — 나라별 사람 수 (담당자, 2026-11)
//
// 나라를 고르는 목록. 아무도 없는 나라는 고를 까닭이 없으니 등록에 있는
// 나라만 준다.
router.get('/:programId/countries', requireAuth, requireProgramAdmin,
  requireScope('comms'), async (req, res) => {
  try {
    const rows = await sql`
      SELECT r.country, COUNT(*)::int AS people
      FROM registrations r
      WHERE r.program_id = ${req.params.programId}
        AND r.country IS NOT NULL AND r.country <> ''
        AND counts_as_participant(r.real_name, r.submitted, r.cancelled_at)
      GROUP BY r.country
      ORDER BY people DESC, r.country
    `;
    res.json(rows);
  } catch (err) {
    console.error('공지 나라 목록 오류:', err);
    res.status(500).json({ error: '서버 오류' });
  }
});

// GET /announcements/:programId/audiences — 대상마다 몇 명에게 가는가 (2026-12)
//
// 보내기 전에 "302호 · 4명에게 갑니다 · 앱 알림 3명" 을 보여 주려는 것이다.
// 보내고 나서야 0명인 것을 알면 늦다. 숫자는 보내기(audienceMembers)와 같은
// 규칙으로 센다 — 여기서 4명이라 했는데 실제로 5명에게 가면 안 된다.
// push 는 알림을 받을 기기를 등록한 사람 수다.
router.get('/:programId/audiences', requireAuth, requireProgramAdmin,
  requireScope('comms'), async (req, res) => {
  const programId = req.params.programId;
  try {
    const [simple] = await sql`
      SELECT
        COUNT(*)::int AS all_people,
        COUNT(*) FILTER (WHERE r.fcm_token IS NOT NULL)::int AS all_push,
        COUNT(*) FILTER (WHERE r.submitted = false)::int AS unsub_people,
        COUNT(*) FILTER (WHERE r.submitted = false AND r.fcm_token IS NOT NULL)::int AS unsub_push,
        COUNT(*) FILTER (WHERE COALESCE(pay.status, 'none') <> 'confirmed')::int AS unpaid_people,
        COUNT(*) FILTER (WHERE COALESCE(pay.status, 'none') <> 'confirmed' AND r.fcm_token IS NOT NULL)::int AS unpaid_push
      FROM registrations r
      LEFT JOIN payments pay ON pay.registration_id = r.id
      WHERE r.program_id = ${programId} AND counts_as_participant(r.real_name, r.submitted, r.cancelled_at)
    `;
    const [room, group, country, service] = await Promise.all([
      sql`
        SELECT rm.id, TRIM(COALESCE(rm.floor, '') || ' ' || rm.name) AS label,
               COUNT(DISTINCT r.id)::int AS people,
               COUNT(DISTINCT r.id) FILTER (WHERE r.fcm_token IS NOT NULL)::int AS push
        FROM rooms rm
        LEFT JOIN room_assignments ra ON ra.room_id = rm.id
        LEFT JOIN registrations r ON r.id = ra.registration_id AND counts_as_participant(r.real_name, r.submitted, r.cancelled_at)
        WHERE rm.program_id = ${programId}
        GROUP BY rm.id ORDER BY rm.floor NULLS FIRST, rm.name
      `,
      sql`
        SELECT g.id, g.name AS label,
               COUNT(DISTINCT r.id)::int AS people,
               COUNT(DISTINCT r.id) FILTER (WHERE r.fcm_token IS NOT NULL)::int AS push
        FROM groups g
        LEFT JOIN group_members gm ON gm.group_id = g.id
        LEFT JOIN registrations r ON r.id = gm.registration_id AND counts_as_participant(r.real_name, r.submitted, r.cancelled_at)
        WHERE g.program_id = ${programId}
        GROUP BY g.id ORDER BY g.name
      `,
      sql`
        SELECT r.country AS id, COUNT(*)::int AS people,
               COUNT(*) FILTER (WHERE r.fcm_token IS NOT NULL)::int AS push
        FROM registrations r
        WHERE r.program_id = ${programId} AND counts_as_participant(r.real_name, r.submitted, r.cancelled_at)
          AND r.country IS NOT NULL AND r.country <> ''
        GROUP BY r.country ORDER BY people DESC, r.country
      `,
      sql`
        SELECT ss.service_key AS id, COUNT(DISTINCT r.id)::int AS people,
               COUNT(DISTINCT r.id) FILTER (WHERE r.fcm_token IS NOT NULL)::int AS push
        FROM service_signups ss
        JOIN registrations r ON r.id = ss.registration_id
        WHERE r.program_id = ${programId} AND counts_as_participant(r.real_name, r.submitted, r.cancelled_at)
          AND ss.status NOT IN ('declined', 'rejected')
        GROUP BY ss.service_key
      `,
    ]);
    res.json({
      all: { people: simple.all_people, push: simple.all_push },
      unsubmitted: { people: simple.unsub_people, push: simple.unsub_push },
      unpaid: { people: simple.unpaid_people, push: simple.unpaid_push },
      room, group, country, service,
    });
  } catch (err) {
    console.error('공지 대상 인원 오류:', err);
    res.status(500).json({ error: '서버 오류' });
  }
});

// GET /announcements/:programId — 지난 공지 (담당자)
router.get('/:programId', requireAuth, requireProgramAdmin,
  requireScope('comms'), async (req, res) => {
  try {
    const rows = await sql`
      SELECT a.id, a.title, a.body, a.audience_kind, a.audience_id,
             a.recipients, a.pushed, a.sent_at,
             a.title_i18n, a.body_i18n, a.source_lang,
             -- 몇 명이 읽었는지(083). 푸시가 안 닿는 지금은 이것이 유일한
             -- "전해졌는가" 의 표시다.
             (SELECT COUNT(*)::int FROM announcement_recipients ar
               WHERE ar.announcement_id = a.id AND ar.read_at IS NOT NULL)
               AS read_count,
             a.is_special,
             (SELECT COUNT(*)::int FROM announcement_recipients ar
               WHERE ar.announcement_id = a.id AND ar.acked_at IS NOT NULL)
               AS ack_count
      FROM announcements a
      WHERE a.program_id = ${req.params.programId}
      ORDER BY a.sent_at DESC
      LIMIT 50
    `;
    res.json(rows);
  } catch (err) {
    console.error('공지 목록 조회 오류:', err);
    res.status(500).json({ error: '서버 오류' });
  }
});

// GET /announcements/:programId/:id/unacked — 특별 메시지를 아직 확인하지
// 않은 사람 (담당자, 085). 이름과 방을 주어 찾아가 말할 수 있게 한다.
router.get('/:programId/:id/unacked', requireAuth, requireProgramAdmin,
  requireScope('comms'), async (req, res) => {
  try {
    const rows = await sql`
      SELECT display_name(r.bible_name, r.real_name) AS name, r.country,
             (SELECT rm.name FROM room_assignments ra
               JOIN rooms rm ON rm.id = ra.room_id
               WHERE ra.registration_id = r.id) AS room
      FROM announcement_recipients ar
      JOIN announcements a ON a.id = ar.announcement_id
      JOIN registrations r ON r.id = ar.registration_id
      WHERE a.id = ${req.params.id} AND a.program_id = ${req.params.programId}
        AND ar.acked_at IS NULL
      ORDER BY 1
    `;
    res.json(rows);
  } catch (err) {
    console.error('미확인자 조회 오류:', err);
    res.status(500).json({ error: '서버 오류' });
  }
});

// POST /announcements/:programId — 공지 보내기 (담당자)
router.post('/:programId', requireAuth, requireProgramAdmin,
  requireScope('comms'), async (req, res) => {
  const programId = req.params.programId;
  const title = clean(req.body?.title, MAX_TITLE);
  const body = clean(req.body?.body, MAX_BODY);
  // 특별 메시지(085) — 화면 전체로 띄우고 확인을 받는다.
  const special = req.body?.special === true;

  if (body === '') {
    return res.status(400).json({ error: '보낼 내용이 없습니다' });
  }

  // 이상한 대상이면 **아무에게도 보내지 않는다.** 한 방에만 보내려던 공지가
  // 전원에게 가는 쪽이 가장 나쁘다.
  const audience = audienceFromBody(req.body);
  if (audience === null) {
    return res.status(400).json({ error: '보낼 대상이 올바르지 않습니다' });
  }

  try {
    const [program] = await sql`
      SELECT id, name FROM programs
      WHERE id = ${programId} AND is_active = true
    `;
    if (!program) {
      return res.status(404).json({ error: '프로그램을 찾을 수 없습니다' });
    }

    // 방·조가 이 수양회의 것인지 본다. 남의 수양회 id 로 보내면 그쪽
    // 사람들에게 알림이 간다.
    if (audience.kind === 'room') {
      const [room] = await sql`
        SELECT id FROM rooms
        WHERE id = ${audience.id} AND program_id = ${programId}
      `;
      if (!room) return res.status(404).json({ error: '방을 찾을 수 없습니다' });
    }
    if (audience.kind === 'group') {
      const [group] = await sql`
        SELECT id FROM groups
        WHERE id = ${audience.id} AND program_id = ${programId}
      `;
      if (!group) return res.status(404).json({ error: '조를 찾을 수 없습니다' });
    }

    // 받는 사람을 먼저 고른다(083). 아무도 없으면 보내지 않는다 —
    // "보냈습니다" 가 떴는데 아무도 못 받는 쪽이 담당자를 가장 헷갈리게 한다.
    const members = await audienceMembers(sql, programId, audience);
    if (!members || members.length === 0) {
      return res.status(400).json({ error: '받을 사람이 없습니다' });
    }

    // 네 언어로 옮긴다(070). 담당자가 적은 언어는 원문 그대로 남는다.
    //
    // 번역기를 안 붙였거나 실패하면 빈손으로 돌아오고, 그때는 예전처럼
    // 원문이 그대로 나간다 — **공지 자체는 반드시 나가야 한다.**
    const tr = await translateAnnouncement({
      title: title || null,
      body,
      sourceLang: pickLanguage(req.headers['accept-language']),
    });

    // 공지와 받는 사람을 한 번에 적는다. 반만 적히면 공지는 있는데 아무의
    // 공지함에도 없다.
    const regIds = members.map((m) => m.registration_id);
    const row = await sql.transaction(async (client) => {
      const { rows: [a] } = await client.query(
        `INSERT INTO announcements (program_id, title, body, audience_kind,
                                    audience_id, recipients, sent_by,
                                    title_i18n, body_i18n, source_lang,
                                    is_special)
         VALUES ($1, $2, $3, $4, $5, $6, $7, $8::jsonb, $9::jsonb, $10, $11)
         RETURNING id, title, body, audience_kind, audience_id, recipients,
                   pushed, sent_at, title_i18n, body_i18n, source_lang,
                   is_special`,
        [programId, title || null, body, audience.kind, audience.id ?? null,
         regIds.length, req.user.leaderId ?? null,
         JSON.stringify(tr.title), JSON.stringify(tr.body), tr.sourceLang,
         special],
      );
      await client.query(
        `INSERT INTO announcement_recipients (announcement_id, registration_id)
         SELECT $1, unnest($2::uuid[])
         ON CONFLICT DO NOTHING`,
        [a.id, regIds],
      );
      return a;
    });

    // 푸시는 기기를 등록한 사람에게만 간다. 사람마다 제 언어로(056).
    // 실패해도 공지는 이미 공지함에 있다.
    const pushed = await pushToMembers(
      members,
      title ? { i18n: tr.title, fallback: title } : program.name,
      { i18n: tr.body, fallback: body },
      { type: special ? 'special' : 'announcement', programId },
    );
    if (pushed > 0) {
      await sql`UPDATE announcements SET pushed = ${pushed} WHERE id = ${row.id}`;
      row.pushed = pushed;
    }
    row.read_count = 0;
    row.ack_count = 0;

    notifyProgramAdmins(programId, { key: 'admAnnouncement', params: { body } }).catch((e) =>
      console.error('공지 텔레그램 실패:', e),
    );

    console.log(`[ANNOUNCE] programId=${programId} kind=${audience.kind} people=${regIds.length} pushed=${pushed} leaderId=${req.user.leaderId}`);
    res.status(201).json(row);
  } catch (err) {
    console.error('공지 보내기 오류:', err);
    res.status(500).json({ error: '서버 오류' });
  }
});

export default router;
