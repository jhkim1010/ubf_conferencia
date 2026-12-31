import 'dotenv/config';
import { say } from './services/notify_text.js';
import express from 'express';
import cors from 'cors';
import helmet from 'helmet';
import rateLimit from 'express-rate-limit';
import cron from 'node-cron';
import { sql } from './db.js';
import jwt from 'jsonwebtoken';
import {
  googleLogin, appleLogin, requireAuth, effectiveRole,
  deviceKeyEnroll, deviceKeyLogin, deviceKeyRevoke,
} from './middleware/auth.js';
import { deleteAccount, AccountDeleteBlocked } from './services/account_delete.js';
import { claimInvitedRegistrations } from './services/admin_registration.js';
import { sendDailySummary } from './services/telegram.js';
import { notifyProgramParticipants, sendPushNotification } from './services/fcm.js';
import { rolesOf, tallyRole } from './services/service_roles.js';
import programsRouter from './routes/programs.js';
import registrationsRouter from './routes/registrations.js';
import leadersRouter from './routes/leaders.js';
import paymentsRouter from './routes/payments.js';
import adminsRouter from './routes/admins.js';
import schedulesRouter from './routes/schedules.js';
import announcementsRouter from './routes/announcements.js';
import sosRouter from './routes/sos.js';
import roomsRouter from './routes/rooms.js';
import groupsRouter from './routes/groups.js';
import buddyRequestsRouter from './routes/buddy_requests.js';
import changeRequestsRouter from './routes/change_requests.js';
import companionsRouter from './routes/companions.js';
import assignmentsRouter from './routes/assignments.js';
import transportRouter from './routes/transport.js';
import serviceSignupsRouter from './routes/service_signups.js';
import telegramRouter from './routes/telegram.js';
import { pickLanguage, errorText } from './services/messages.js';
import ledgerRouter from './routes/ledger.js';
import mediaRouter, { mediaStatic } from './routes/media.js';
import libraryRouter from './routes/library.js';
import cardsRouter from './routes/cards.js';

const app = express();
const PORT = process.env.PORT ?? 3000;
const IS_PROD = process.env.NODE_ENV === 'production';

// ── 기동 전 안전 점검 ────────────────────────────────────────
// 설정이 빠졌을 때 조용히 취약한 상태로 뜨는 것보다 아예 뜨지 않는 편이 낫다.
{
  const fail = [];
  if (!process.env.DATABASE_URL) fail.push('DATABASE_URL 미설정');
  if (!process.env.JWT_SECRET) fail.push('JWT_SECRET 미설정');
  else if (process.env.JWT_SECRET.length < 32) fail.push('JWT_SECRET 이 32자 미만');
  if (IS_PROD && !process.env.ALLOWED_ORIGINS) {
    fail.push('운영 환경인데 ALLOWED_ORIGINS 미설정');
  }
  if (fail.length > 0) {
    console.error('✗ 기동 거부 — 설정 문제:');
    for (const f of fail) console.error('   · ' + f);
    process.exit(1);
  }
}

// ── 보안 헤더 ────────────────────────────────────────────────
// 이 서버는 JSON API 만 제공한다. 정적 파일은 nginx 가 서빙하므로
// CSP 는 nginx 쪽에서 붙인다(여기서 켜면 API 응답에만 걸려 의미가 없다).
app.use(helmet({ contentSecurityPolicy: false }));

// nginx 뒤에 있을 때 실제 클라이언트 IP 를 얻으려면 필요하다.
// 없으면 레이트 리밋이 모든 요청을 프록시 IP 하나로 묶어 무력해진다.
if (IS_PROD) app.set('trust proxy', 1);

// ── 레이트 리밋 ──────────────────────────────────────────────
// 인증 경로는 별도로 더 조인다. 무차별 시도와 토큰 발급 남용을 막는다.
//
// **실패한 시도만 센다(2026-12).** 예전에는 성공까지 IP 하나에 15분 20번이라,
// 행사장 와이파이처럼 여럿이 한 IP 로 나가는 곳에서 스무 명째부터 로그인이
// 막혔다. 구글 토큰·기기 열쇠(32바이트)는 맞혀 볼 수 있는 값이 아니므로,
// 막을 것은 실패를 되풀이하는 쪽뿐이다.
const authLimiter = rateLimit({
  windowMs: 15 * 60 * 1000,
  limit: 100,
  skipSuccessfulRequests: true,
  standardHeaders: 'draft-7',
  legacyHeaders: false,
  message: { error: '시도가 너무 잦습니다. 잠시 후 다시 시도해 주세요.' },
});
const apiLimiter = rateLimit({
  windowMs: 60 * 1000,
  limit: 300,
  standardHeaders: 'draft-7',
  legacyHeaders: false,
  message: { error: '요청이 너무 많습니다.' },
});

// CORS 설정
const allowedOrigins = (process.env.ALLOWED_ORIGINS ?? '').split(',');
app.use(cors({
  origin: (origin, callback) => {
    if (!origin || allowedOrigins.includes(origin)) {
      callback(null, true);
    } else {
      callback(new Error('CORS 정책 위반'));
    }
  },
  credentials: true,
}));

app.use(express.json({ limit: '10mb' }));

// 오류 문구는 **영어와 스페인어를 함께** 내보낸다 (055·070).
//
// 라우트는 한국어로 적는다 — 이 저장소의 관례이고, 109 곳을 고치면 그중
// 하나는 반드시 빠뜨린다. 대신 응답이 나가는 길목에서 갈아 끼운다.
//
// 기기 언어를 따르지 않는다. 오류는 혼자 읽고 끝나는 말이 아니라 옆 사람에게
// 보여 주며 묻는 말이라, 화면에 한 언어만 있으면 그 순간 쓸모가 없어진다.
// 번역표에 없는 말은 한국어 그대로 나간다.
app.use((req, res, next) => {
  const json = res.json.bind(res);
  res.json = (body) => {
    if (body && typeof body === 'object' && typeof body.error === 'string') {
      return json({ ...body, error: errorText(body.error) });
    }
    return json(body);
  };
  next();
});

// 헬스체크 (리미터 적용 전 — 모니터링이 막히면 안 된다)
app.get('/health', (_, res) => res.json({ status: 'ok' }));

app.use(apiLimiter);

// 인증
app.post('/auth/google', authLimiter, googleLogin);
app.post('/auth/apple', authLimiter, appleLogin);
// 지문·얼굴로 로그인 — 기기 열쇠(093). 받기는 로그인한 뒤에만, 쓰기·지우기는
// 열쇠 자체로 확인한다(로그인 표가 이미 끝났을 때 쓰는 것이므로).
app.post('/auth/device-key', authLimiter, requireAuth, deviceKeyEnroll);
app.post('/auth/device-key/login', authLimiter, deviceKeyLogin);
app.delete('/auth/device-key', authLimiter, deviceKeyRevoke);
// /auth/dev-login — 개발 전용 테스트 로그인 (OAuth 생략)
//
// 이 엔드포인트는 **아무 이메일로나 유효한 JWT 를 발급한다.** 열려 있으면
// 누구든 director 를 포함한 임의의 계정으로 로그인할 수 있고, 참석자 명부·
// 질병 정보·위치가 그대로 열린다.
//
// 이전에는 NODE_ENV !== 'production' 이면 열렸다. 즉 NODE_ENV 를 빠뜨리면
// 켜지는 fail-open 구조였다. 이제 ENABLE_DEV_LOGIN=1 을 **명시**해야만 켜진다.
// 설정을 빠뜨리면 꺼진다(fail-closed).
const DEV_LOGIN_ENABLED = !IS_PROD && process.env.ENABLE_DEV_LOGIN === '1';

app.post('/auth/dev-login', authLimiter, async (req, res) => {
  if (!DEV_LOGIN_ENABLED) {
    return res.status(404).json({ error: 'Not found' });
  }

  const email = req.body.email ?? 'dev@test.com';
  const name  = req.body.name  ?? '테스트 사용자';

  try {
    const [user] = await sql`
      INSERT INTO users (google_id, email, name, profile_completed)
      VALUES (${'dev:' + email}, ${email}, ${name}, TRUE)
      ON CONFLICT (google_id)
      DO UPDATE SET name = EXCLUDED.name, updated_at = NOW()
      RETURNING id, email, name, role, age, region, profile_completed AS "profileCompleted"
    `;

    const [leader] = await sql`SELECT id FROM leaders WHERE user_id = ${user.id}`;
    const role     = effectiveRole(user.role, !!leader);
    const isLeader = role === 'director' || role === 'admin';

    const token = jwt.sign(
      { userId: user.id, email: user.email, name: user.name, role, isLeader, leaderId: leader?.id ?? null },
      process.env.JWT_SECRET,
      { expiresIn: '24h' }
    );

    console.log(`[DEV-LOGIN] email=${email} userId=${user.id} role=${role}`);
    res.json({ token, user: { id: user.id, email: user.email, name: user.name, role }, isLeader });
  } catch (err) {
    console.error('dev-login 오류:', err);
    res.status(500).json({ error: '서버 오류' });
  }
});

// /auth/me — DB에서 최신 프로필 조회
app.get('/auth/me', requireAuth, async (req, res) => {
  try {
    // 앱을 켤 때마다 불린다. 사람이 앱 언어를 바꾸면 여기서 따라온다(056) —
    // 로그인 때만 남기면 한 번 정한 언어에 영영 묶인다.
    const lang = pickLanguage(req.headers['accept-language']);
    await sql`
      UPDATE users SET ui_language = ${lang}
      WHERE id = ${req.user.userId}
        AND COALESCE(ui_language, '') IS DISTINCT FROM ${lang}
    `;
    // 담당자가 이 사람 이메일로 만들어 둔 등록을 붙인다(084). 앱을 켤 때마다
    // 불리므로, 로그인해 둔 채인 사람도 다음에 앱을 열면 자기 등록이 보인다.
    await claimInvitedRegistrations(req.user.userId);

    const [user] = await sql`
      SELECT id AS "userId", email, name, role, age, region, profile_completed AS "profileCompleted"
      FROM users WHERE id = ${req.user.userId}
    `;
    if (!user) return res.status(401).json({ error: '사용자 없음' });

    // 이미 아는 전화번호(068). 등록 화면이 이것으로 칸을 미리 채운다.
    //
    // **지난 등록이 명함보다 앞선다.** 등록에 적은 것이 그 사람이 수양회
    // 연락용으로 고른 번호이고, 명함은 나눔용이라 다를 수 있다.
    // 구글은 전화번호를 주지 않으므로 출처는 이 둘뿐이다.
    const [known] = await sql`
      SELECT COALESCE(
               (SELECT NULLIF(btrim(r.phone), '')
                  FROM registrations r
                 WHERE r.user_id = ${req.user.userId}
                   AND NULLIF(btrim(r.phone), '') IS NOT NULL
                 ORDER BY r.updated_at DESC NULLS LAST
                 LIMIT 1),
               (SELECT NULLIF(btrim(c.phone), '')
                  FROM profile_cards c
                 WHERE c.user_id = ${req.user.userId})
             ) AS phone`;

    const [leader] = await sql`SELECT id FROM leaders WHERE user_id = ${req.user.userId}`;
    // 화면은 role 로 분기한다(홈이 리더용인지 참가자용인지). isLeader 만
    // 맞춰 두고 role 을 그대로 돌려주면 리더가 참가자 홈을 보게 된다.
    const role = effectiveRole(user.role, !!leader);
    res.json({
      ...user,
      role,
      isLeader: role === 'director' || role === 'admin',
      leaderId: leader?.id ?? null,
      knownPhone: known?.phone ?? null,
    });
  } catch (err) {
    console.error('/auth/me 오류:', err);
    res.status(500).json({ error: '서버 오류' });
  }
});

// DELETE /auth/me — 본인 계정 삭제 (애플 심사 지침 5.1.1(v))
// 등록·입금·동반자 기록이 함께 지워진다. 수양회를 만든 사람은 막는다.
app.delete('/auth/me', requireAuth, async (req, res) => {
  try {
    const done = await deleteAccount(req.user.userId);
    console.log(`[ACCOUNT] 삭제 | userId=${req.user.userId} done=${done}`);
    res.json({ ok: true });
  } catch (err) {
    if (err instanceof AccountDeleteBlocked) {
      return res.status(409).json({ error: err.reason, reason: err.reason });
    }
    console.error('계정 삭제 오류:', err);
    res.status(500).json({ error: '서버 오류' });
  }
});

// /auth/profile — 프로필 저장 (이름 확정, 나이, 지역)
app.patch('/auth/profile', requireAuth, async (req, res) => {
  const { name, age, region } = req.body;
  if (!name || !age || !region) {
    return res.status(400).json({ error: 'name, age, region 모두 필요합니다' });
  }
  try {
    await sql`
      UPDATE users
      SET name = ${name}, age = ${age}, region = ${region},
          profile_completed = TRUE, updated_at = NOW()
      WHERE id = ${req.user.userId}
    `;
    console.log(`[PROFILE] 완료 | userId=${req.user.userId} name="${name}" age=${age} region="${region}"`);
    res.json({ ok: true });
  } catch (err) {
    console.error('/auth/profile 오류:', err);
    res.status(500).json({ error: '서버 오류' });
  }
});

// API 라우터
app.use('/programs', programsRouter);
app.use('/registrations', registrationsRouter);
app.use('/leaders', leadersRouter);
app.use('/payments', paymentsRouter);
app.use('/admins', adminsRouter);
app.use('/schedules', schedulesRouter);
app.use('/announcements', announcementsRouter);
app.use('/sos', sosRouter);
app.use('/rooms', roomsRouter);
app.use('/groups', groupsRouter);
app.use('/buddy-requests', buddyRequestsRouter);
// 조·숙소 변경 요구(090) — 참가자가 담당자에게.
app.use('/change-requests', changeRequestsRouter);
app.use('/companions', companionsRouter);
app.use('/assignments', assignmentsRouter);
app.use('/transport', transportRouter);
app.use('/service-signups', serviceSignupsRouter);
app.use('/telegram', telegramRouter);
app.use('/ledger', ledgerRouter);
app.use('/media', mediaRouter);
app.use('/library', libraryRouter);
app.use('/cards', cardsRouter);

// 올린 이미지 내보내기. 운영에서는 nginx 가 먼저 잡으므로 여기까지 오지
// 않는다 — 로컬(serve-web.sh)에서 사진을 확인하기 위한 경로다.
app.use('/media', mediaStatic);

// 에러 핸들러
app.use((err, req, res, _next) => {
  console.error(err.stack);
  res.status(500).json({ error: '서버 내부 오류' });
});

// ─── Cron: 매분 일정 알림 확인 (시작 5분 전 발송) ──────────────
// scheduled_at은 UTC로 저장되므로 타임존 무관하게 NOW() 비교가 정확함
// 각 일정의 timezone 컬럼은 앱 표시용이며 cron 로직에는 영향 없음
cron.schedule('* * * * *', async () => {
  try {
    const due = await sql`
      SELECT ps.id, ps.program_id, ps.title, ps.description, ps.service_key,
             p.name AS program_name, p.service_options
      FROM program_schedules ps
      JOIN programs p ON p.id = ps.program_id
      WHERE ps.notification_sent = false
        AND ps.scheduled_at BETWEEN NOW() + INTERVAL '4 minutes 30 seconds'
                                 AND NOW() + INTERVAL '5 minutes 30 seconds'
    `;

    for (const schedule of due) {
      // 손목(Wear OS) 가독성: 행사명이 제목에 먼저, 본문은 "5분 후 시작"이 앞쪽.
      // (프로그램명은 제목 공간을 차지하므로 본문 끝으로)
      const title = `📅 ${schedule.title}`;
      const body  = schedule.description
        ? `5분 후 시작 · ${schedule.description} · ${schedule.program_name}`
        : `5분 후 시작 · ${schedule.program_name}`;

      // 이 순서에 이어 둔 봉사가 아직 모자라면 한 줄을 얹는다(045).
      //
      // 사람들이 그 일을 가장 떠올리는 순간이 바로 이때다. 알림을 하나 더
      // 만드는 것보다 낫다 — 알림이 늘어날수록 사람들은 알림 자체를 끈다.
      //
      // **모자랄 때만 붙인다.** 다 찬 역할까지 알리면 정작 급한 일정 알림도
      // 무시당한다.
      let extra = '';
      if (schedule.service_key) {
        try {
          const signups = await sql`
            SELECT ss.service_key, ss.status
            FROM service_signups ss
            JOIN registrations r ON r.id = ss.registration_id
            WHERE r.program_id = ${schedule.program_id}
              AND counts_as_participant(r.real_name, r.submitted, r.cancelled_at)
          `;
          const role = rolesOf(schedule.service_options).find(
            (x) => x.key === schedule.service_key,
          );
          const tally = role ? tallyRole(role, signups) : null;
          if (tally && tally.short > 0) {
            extra = ` · 봉사자 ${tally.short}명이 아직 부족합니다`;
            // 참가자 홈에 "제가 하겠습니다" 가 뜨도록 열린 요청을 만든다.
            // 이미 열려 있으면 그대로 둔다 — 같은 자리를 두 줄로 만들 이유가 없다.
            await sql`
              INSERT INTO service_calls (program_id, service_key, message,
                                         short_at_send)
              SELECT ${schedule.program_id}, ${schedule.service_key},
                     ${schedule.title}, ${tally.short}
              WHERE NOT EXISTS (
                SELECT 1 FROM service_calls
                WHERE program_id = ${schedule.program_id}
                  AND service_key = ${schedule.service_key}
                  AND closed_at IS NULL
              )
            `;
          }
        } catch (e) {
          // 봉사 한 줄 때문에 일정 알림 자체가 안 나가면 안 된다.
          console.error('[schedule] 봉사 안내 실패:', e.message);
        }
      }

      // FCM으로 참가자 전체에게 알림
      await notifyProgramParticipants(sql, schedule.program_id, title, body + extra, {
        type: 'schedule',
        scheduleId: schedule.id,
        programId: schedule.program_id,
        serviceKey: schedule.service_key ?? '',
      });

      // 발송 완료 표시
      await sql`
        UPDATE program_schedules SET notification_sent = true WHERE id = ${schedule.id}
      `;

      console.log(`[schedule] 알림 전송: ${title}`);
    }
  } catch (err) {
    console.error('[cron schedule] 오류:', err.message);
  }
});

// ── 출발 3시간 전 자가 확인 (026) ────────────────────────────
//
// 운항 API 를 쓰지 않는다. 출발 예정 3시간 전에 본인에게 묻고 본인이 답한다 —
// 공항에 있는 사람보다 정확한 소식통은 없고, 무료 API 는 참가자가 수백 명이면
// 한도를 넘긴다.
//
// 한 번만 묻는다(departure_check_asked_at). 매 분 다시 물으면 알림이 계속 울려
// 사람들이 알림을 꺼 버리고, 그러면 정작 필요한 것도 못 받는다.
cron.schedule('* * * * *', async () => {
  try {
    const due = await sql`
      SELECT r.id, r.program_id, r.fcm_token, u.ui_language,
             COALESCE(
               r.departure_flight->>'scheduled_departure',
               r.arrival_flight->>'scheduled_departure'
             ) AS depart_at
        FROM registrations r
        JOIN programs p ON p.id = r.program_id
        LEFT JOIN users u ON u.id = r.user_id
       WHERE r.departure_check_asked_at IS NULL
         AND r.submitted = true
         AND r.cancelled_at IS NULL
         AND p.is_active = true
         AND COALESCE(
               r.departure_flight->>'scheduled_departure',
               r.arrival_flight->>'scheduled_departure'
             )::timestamptz
             BETWEEN NOW() + INTERVAL '2 hours 59 minutes'
                 AND NOW() + INTERVAL '3 hours 1 minute'
    `;

    for (const r of due) {
      if (r.fcm_token) {
        await sendPushNotification(
          [r.fcm_token],
          say('departureCheckTitle', {}, r.ui_language),
          say('departureCheckBody', {}, r.ui_language),
          { type: 'departure_check', programId: r.program_id },
        );
      }
      // 푸시 토큰이 없어도 물어본 것으로 남긴다. 앱을 열면 화면에서 묻는다 —
      // 토큰이 없다고 매 분 다시 조회하면 그 사람만 영원히 대상으로 남는다.
      await sql`
        UPDATE registrations SET departure_check_asked_at = NOW() WHERE id = ${r.id}
      `;
    }
  } catch (err) {
    console.error('[cron departure-check] 오류:', err.message);
  }
});

// ─── Cron: 매일 19:00 일일 요약 Telegram 전송 ─────────────────
cron.schedule('0 19 * * *', () => {
  console.log('[cron] 일일 요약 전송 시작...');
  sendDailySummary().catch(err =>
    console.error('[cron] 일일 요약 전송 실패:', err.message)
  );
}, { timezone: 'Asia/Seoul' });

app.listen(PORT, () => {
  console.log(`UBF API 서버 실행 중: http://localhost:${PORT}`);
  console.log(`환경: ${process.env.NODE_ENV ?? 'development'}`);
  // 위험한 설정은 눈에 띄게 알린다. 조용히 켜져 있는 것이 가장 나쁘다.
  if (DEV_LOGIN_ENABLED) {
    console.warn('⚠ /auth/dev-login 이 열려 있습니다 (ENABLE_DEV_LOGIN=1).');
    console.warn('  아무 이메일로나 로그인됩니다. 공개 서버에서는 절대 켜지 마십시오.');
  } else {
    console.log('dev-login: 비활성 (404)');
  }
});
