import { say } from './notify_text.js';
import { pickText } from './translate_api.js';

// Firebase Cloud Messaging (FCM) 서비스
// 환경변수: FIREBASE_SERVICE_ACCOUNT (서비스 계정 JSON 문자열)
// Firebase Console → 프로젝트 설정 → 서비스 계정 → 새 비공개 키 생성

let _messaging = null;

// firebase-admin 초기화 (FIREBASE_SERVICE_ACCOUNT 환경변수가 있을 때만 활성화)
async function getMessaging() {
  if (_messaging) return _messaging;

  const serviceAccountJson = process.env.FIREBASE_SERVICE_ACCOUNT;
  if (!serviceAccountJson) return null;

  try {
    const admin = (await import('firebase-admin')).default;
    if (!admin.apps.length) {
      const serviceAccount = JSON.parse(serviceAccountJson);
      admin.initializeApp({
        credential: admin.credential.cert(serviceAccount),
      });
    }
    _messaging = admin.messaging();
    return _messaging;
  } catch (err) {
    console.warn('Firebase Admin 초기화 실패:', err.message);
    return null;
  }
}

// ─── 단일 또는 다중 토큰에 푸시 알림 전송 ─────────────────────
export async function sendPushNotification(tokens, title, body, data = {}) {
  if (!tokens || tokens.length === 0) return;

  const messaging = await getMessaging();
  if (!messaging) {
    console.warn('Firebase 미설정 — FCM 전송 건너뜀');
    return;
  }

  // 유효한 토큰만 필터링
  const validTokens = tokens.filter(t => t && typeof t === 'string');
  if (validTokens.length === 0) return;

  try {
    if (validTokens.length === 1) {
      await messaging.send({
        token: validTokens[0],
        notification: { title, body },
        data,
        android: { priority: 'high' },
        apns: { payload: { aps: { sound: 'default' } } },
      });
    } else {
      // 최대 500개씩 배치 전송
      const chunks = [];
      for (let i = 0; i < validTokens.length; i += 500) {
        chunks.push(validTokens.slice(i, i + 500));
      }
      for (const chunk of chunks) {
        await messaging.sendEachForMulticast({
          tokens: chunk,
          notification: { title, body },
          data,
          android: { priority: 'high' },
          apns: { payload: { aps: { sound: 'default' } } },
        });
      }
    }
    console.log(`FCM 전송 완료 (${validTokens.length}명): ${title}`);
  } catch (err) {
    console.error('FCM 전송 오류:', err.message);
  }
}

// ─── 고른 사람들에게만 알림 전송 (044) ──────────────────────────
//
// 전체에게만 보낼 수 있으면 쓸모가 반이다. "302호 사람들만", "3조만" 처럼
// 좁혀 보내야 할 일이 실제로 더 많다.
//
// **좁히려던 것이 넓어지는 쪽이 가장 나쁘다.** 그래서 모르는 갈래가 오면
// 아무에게도 보내지 않는다 — 전체로 떨어뜨리지 않는다.

/// 알림 문구를 그 사람의 언어로 짓는다(056).
///
/// 세 가지가 들어온다.
///
///   문자열          담당자가 손으로 적은 말. 그대로 둔다.
///   {key, params}   우리가 지어 둔 문구. 표에서 그 언어를 꺼낸다.
///   {i18n, fallback} 담당자가 적고 기계가 옮긴 말(070). 그 언어가 없으면
///                   원문으로 돌아간다 — 번역이 실패한 언어가 여기로 온다.
export function renderPush(v, lang) {
  if (typeof v === 'string') return v;
  if (!v || typeof v !== 'object') return '';
  if (v.i18n || v.fallback !== undefined) {
    return pickText(v.i18n, lang || 'ko', v.fallback ?? '');
  }
  return say(v.key, v.params, lang || 'ko');
}

/// 대상에 드는 사람들 — 기기가 있든 없든.
///
/// 공지는 앱 안 공지함에도 남는다(2026-11). 푸시는 기기를 등록한 사람에게만
/// 가지만, 공지함은 대상 전원이 본다. 그래서 사람을 먼저 고르고 기기는
/// 그다음에 거른다. 취소한 사람·이름 없는 빈 등록은 어느 갈래에서도 뺀다.
///
/// 모르는 갈래면 null — 부르는 쪽이 아무에게도 보내지 않는다.
export async function audienceMembers(sql, programId, audience) {
  const kind = audience?.kind;
  const id = audience?.id ?? null;
  if (kind === 'all') {
    return sql`
      SELECT r.id AS registration_id, r.fcm_token, u.ui_language
      FROM registrations r LEFT JOIN users u ON u.id = r.user_id
      WHERE r.program_id = ${programId} AND counts_as_participant(r.real_name, r.submitted, r.cancelled_at)
    `;
  }
  if (kind === 'room') {
    return sql`
      SELECT DISTINCT r.id AS registration_id, r.fcm_token, u.ui_language
      FROM registrations r LEFT JOIN users u ON u.id = r.user_id
      JOIN room_assignments ra ON ra.registration_id = r.id
      JOIN rooms rm ON rm.id = ra.room_id
      WHERE rm.id = ${id} AND rm.program_id = ${programId} AND counts_as_participant(r.real_name, r.submitted, r.cancelled_at)
    `;
  }
  if (kind === 'group') {
    return sql`
      SELECT DISTINCT r.id AS registration_id, r.fcm_token, u.ui_language
      FROM registrations r LEFT JOIN users u ON u.id = r.user_id
      JOIN group_members gm ON gm.registration_id = r.id
      JOIN groups g ON g.id = gm.group_id
      WHERE g.id = ${id} AND g.program_id = ${programId} AND counts_as_participant(r.real_name, r.submitted, r.cancelled_at)
    `;
  }
  if (kind === 'country') {
    return sql`
      SELECT r.id AS registration_id, r.fcm_token, u.ui_language
      FROM registrations r LEFT JOIN users u ON u.id = r.user_id
      WHERE r.program_id = ${programId} AND r.country = ${id} AND counts_as_participant(r.real_name, r.submitted, r.cancelled_at)
    `;
  }
  if (kind === 'unsubmitted') {
    return sql`
      SELECT r.id AS registration_id, r.fcm_token, u.ui_language
      FROM registrations r LEFT JOIN users u ON u.id = r.user_id
      WHERE r.program_id = ${programId} AND r.submitted = false AND counts_as_participant(r.real_name, r.submitted, r.cancelled_at)
    `;
  }
  if (kind === 'unpaid') {
    return sql`
      SELECT r.id AS registration_id, r.fcm_token, u.ui_language
      FROM registrations r LEFT JOIN users u ON u.id = r.user_id
      LEFT JOIN payments pay ON pay.registration_id = r.id
      WHERE r.program_id = ${programId}
        AND COALESCE(pay.status, 'none') <> 'confirmed' AND counts_as_participant(r.real_name, r.submitted, r.cancelled_at)
    `;
  }
  if (kind === 'service') {
    // 그 역할을 **맡은** 사람. 거절·반려는 뺀다 — 안 하겠다고 한 사람에게
    // 그 일의 공지를 보내면 안 된다.
    return sql`
      SELECT DISTINCT r.id AS registration_id, r.fcm_token, u.ui_language
      FROM registrations r LEFT JOIN users u ON u.id = r.user_id
      JOIN service_signups ss ON ss.registration_id = r.id
      WHERE r.program_id = ${programId}
        AND ss.service_key = ${id}
        AND ss.status NOT IN ('declined', 'rejected') AND counts_as_participant(r.real_name, r.submitted, r.cancelled_at)
    `;
  }
  console.error('알 수 없는 알림 대상:', kind);
  return null;
}

/// 고른 사람들의 기기로 푸시. 보낸 기기 수를 돌려준다.
///
/// 언어별로 나눠 보낸다(056). 한 벌로 지어 보내면 스페인어를 쓰는
/// 사람에게 한국어 알림이 간다.
export async function pushToMembers(members, title, body, data = {}) {
  try {
    const byLang = new Map();
    for (const r of members ?? []) {
      if (!r.fcm_token) continue;
      const k = r.ui_language || 'ko';
      if (!byLang.has(k)) byLang.set(k, new Set());
      byLang.get(k).add(r.fcm_token);
    }
    let sent = 0;
    for (const [lang, set] of byLang) {
      const tokens = [...set];
      await sendPushNotification(
        tokens, renderPush(title, lang), renderPush(body, lang), data,
      );
      sent += tokens.length;
    }
    return sent;
  } catch (err) {
    console.error('대상 알림 전송 오류:', err.message);
    return 0;
  }
}

export async function notifyAudience(sql, programId, audience, title, body, data = {}) {
  try {
    const members = await audienceMembers(sql, programId, audience);
    if (!members) return 0;
    return await pushToMembers(members, title, body, data);
  } catch (err) {
    console.error('대상 알림 전송 오류:', err.message);
    return 0;
  }
}

// ─── 프로그램 참가자 전체에게 알림 전송 ──────────────────────────
export async function notifyProgramParticipants(sql, programId, title, body, data = {}) {
  try {
    const rows = await sql`
      SELECT fcm_token FROM registrations
      WHERE program_id = ${programId}
        AND fcm_token IS NOT NULL
        AND cancelled_at IS NULL
    `;
    const tokens = rows.map(r => r.fcm_token);
    await sendPushNotification(tokens, title, body, data);
  } catch (err) {
    console.error('참가자 FCM 전송 오류:', err.message);
  }
}
