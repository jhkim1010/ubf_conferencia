import { Router } from 'express';
import { sql } from '../db.js';
import { requireAuth, requireProgramAdmin, requireScope } from '../middleware/auth.js';
import { normalizeChangeRequest, visibleToScopes } from '../services/change_request.js';

// 조·숙소 변경 요구 (090, 2026-12)
//
// 참가자 → 담당자. 요구한 본인과 그 수양회의 담당자만 본다 — 이름이 적힌
// 상대에게도 돌려주는 길이 없다. 상대의 수락이 필요한 buddy_requests 와 다르다.
const router = Router();

async function myRegistrationId(userId, programId) {
  const [r] = await sql`
    SELECT id FROM registrations
    WHERE program_id = ${programId} AND user_id = ${userId}
      AND counts_as_participant(real_name, submitted, cancelled_at)
  `;
  return r?.id ?? null;
}

const columns = (rows) => rows.map((r) => ({
  id: r.id,
  kind: r.kind,
  aboutGroup: r.about_group,
  aboutRoom: r.about_room,
  languages: r.languages,
  targetName: r.target_name,
  note: r.note,
  status: r.status,
  createdAt: r.created_at,
}));

// GET /change-requests/:programId/mine — 내가 남긴 요구
router.get('/:programId/mine', requireAuth, async (req, res) => {
  try {
    const regId = await myRegistrationId(req.user.userId, req.params.programId);
    if (!regId) return res.json([]);
    const rows = await sql`
      SELECT * FROM change_requests
      WHERE registration_id = ${regId}
      ORDER BY created_at DESC
    `;
    res.json(columns(rows));
  } catch (err) {
    console.error('내 변경 요구 조회 오류:', err);
    res.status(500).json({ error: '서버 오류' });
  }
});

// POST /change-requests/:programId — 요구 남기기
router.post('/:programId', requireAuth, async (req, res) => {
  const { value, error } = normalizeChangeRequest(req.body);
  if (error) return res.status(400).json({ error: '값이 올바르지 않습니다', field: error });
  try {
    const regId = await myRegistrationId(req.user.userId, req.params.programId);
    if (!regId) return res.status(404).json({ error: '등록 정보가 없습니다' });
    const [row] = await sql`
      INSERT INTO change_requests
        (program_id, registration_id, kind, about_group, about_room, languages, target_name, note)
      VALUES (${req.params.programId}, ${regId}, ${value.kind}, ${value.aboutGroup},
              ${value.aboutRoom}, ${value.languages}, ${value.targetName}, ${value.note})
      RETURNING *
    `;
    res.status(201).json(columns([row])[0]);
  } catch (err) {
    console.error('변경 요구 저장 오류:', err);
    res.status(500).json({ error: '서버 오류' });
  }
});

// DELETE /change-requests/:programId/:id — 내 요구 거두기 (아직 처리 전일 때만)
router.delete('/:programId/:id', requireAuth, async (req, res) => {
  try {
    const regId = await myRegistrationId(req.user.userId, req.params.programId);
    if (!regId) return res.status(404).json({ error: '요청을 찾을 수 없습니다' });
    const rows = await sql`
      DELETE FROM change_requests
      WHERE id = ${req.params.id} AND registration_id = ${regId} AND status = 'open'
      RETURNING id
    `;
    if (rows.length === 0) return res.status(404).json({ error: '요청을 찾을 수 없습니다' });
    res.json({ ok: true });
  } catch (err) {
    console.error('변경 요구 삭제 오류:', err);
    res.status(500).json({ error: '서버 오류' });
  }
});

// GET /change-requests/:programId — 담당자: 이 수양회의 요구 전부
// 조나 숙소를 맡은 사람만 들어온다. 그 안에서도 맡은 쪽만 본다 — 조는
// groups, 방은 rooms (visibleToScopes).
router.get('/:programId', requireAuth, requireProgramAdmin, requireScope('groups', 'rooms'), async (req, res) => {
  try {
    const rows = await sql`
      SELECT cr.*, display_name(r.bible_name, r.real_name) AS requester
      FROM change_requests cr
      JOIN registrations r ON r.id = cr.registration_id
      WHERE cr.program_id = ${req.params.programId}
      ORDER BY (cr.status = 'open') DESC, cr.created_at DESC
    `;
    const mine = rows.filter((r) => visibleToScopes(r, req.adminScopes));
    res.json(mine.map((r) => ({ ...columns([r])[0], requester: r.requester })));
  } catch (err) {
    console.error('변경 요구 목록 오류:', err);
    res.status(500).json({ error: '서버 오류' });
  }
});

// PATCH /change-requests/:programId/:id { status } — 담당자가 처리 표시
// open(확인 전) | done(반영함) | dismissed(반영 안 함). 맡은 쪽 요구만.
router.patch('/:programId/:id', requireAuth, requireProgramAdmin, requireScope('groups', 'rooms'), async (req, res) => {
  const status = req.body?.status;
  if (!['open', 'done', 'dismissed'].includes(status)) {
    return res.status(400).json({ error: '값이 올바르지 않습니다' });
  }
  try {
    const [row] = await sql`
      SELECT * FROM change_requests
      WHERE id = ${req.params.id} AND program_id = ${req.params.programId}
    `;
    if (!row || !visibleToScopes(row, req.adminScopes)) {
      return res.status(404).json({ error: '요청을 찾을 수 없습니다' });
    }
    const [updated] = await sql`
      UPDATE change_requests SET status = ${status}
      WHERE id = ${row.id}
      RETURNING *
    `;
    res.json(columns([updated])[0]);
  } catch (err) {
    console.error('변경 요구 처리 오류:', err);
    res.status(500).json({ error: '서버 오류' });
  }
});

export default router;
