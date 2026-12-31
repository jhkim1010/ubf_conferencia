import { OAuth2Client } from 'google-auth-library';
import jwt from 'jsonwebtoken';
// 분야 목록과 requireScope 는 DB 를 타지 않는 곳에 둔다(위 파일의 설명 참조).
import { SCOPES, EVERY_SCOPE, requireScope } from '../services/admin_scopes.js';

import { sql } from '../db.js';
import { pickLanguage } from '../services/messages.js';
import { verifyAppleToken } from '../services/apple_token.js';
import { claimInvitedRegistrations } from '../services/admin_registration.js';
import {
  newSecret, hashSecret, secretMatches, expiryFrom, isExpired, cleanDeviceName,
} from '../services/device_key.js';

export { SCOPES, EVERY_SCOPE, requireScope };

export async function scopesFor(programId, userId, role) {
  if (role === 'director') return null;
  if (!userId) return false;
  const [row] = await sql`
    SELECT
      -- 만든 사람은 분야를 나누지 않는다.
      EXISTS (
        SELECT 1 FROM programs p JOIN leaders l ON l.id = p.leader_id
        WHERE p.id = ${programId} AND l.user_id = ${userId}
      ) AS owner,
      (SELECT pa.scopes FROM program_admins pa
        WHERE pa.program_id = ${programId} AND pa.user_id = ${userId}) AS scopes,
      EXISTS (
        SELECT 1 FROM program_admins pa
        WHERE pa.program_id = ${programId} AND pa.user_id = ${userId}
      ) AS listed
  `;
  if (!row || (!row.owner && !row.listed)) return false;
  if (row.owner) return null;
  // 059 이전에 세운 사람은 scopes 가 비어 있다. 그때는 전부다 — 어제까지
  // 되던 일이 오늘 안 되면 아무도 이유를 모른다.
  const s = row.scopes;
  if (!Array.isArray(s) || s.length === 0 || s.includes('all')) return null;
  return s;
}

/// programId 를 URL 에서 못 얻는 곳에서 쓴다(입금 승인처럼 :id 가 다른 것일 때).
export async function mayTouch(programId, user, scope) {
  const mine = await scopesFor(programId, user?.userId, user?.role);
  if (mine === false) return false;
  if (mine === null) return true;
  return mine.includes(scope);
}

/// 이 분야를 맡았는지 본다. requireProgramAdmin 뒤에 붙인다.
///
/// 여럿을 적으면 그중 하나만 맡아도 된다 — 대시보드처럼 여러 분야가
/// 함께 보이는 화면이 있다.

const googleClient = new OAuth2Client(process.env.GOOGLE_CLIENT_ID);

// 이 사용자의 실제 역할. director > admin(leaders 행이 있으면) > participant.
//
// 예전에는 로그인 경로마다 `user.role ?? (leader ? 'admin' : 'participant')`
// 로 적혀 있었는데, users.role 은 NOT NULL 에 기본값이 'participant' 라
// `??` 분기가 한 번도 실행되지 않았다. 그래서 인앱으로 리더가 된 사람이
// 앱을 다시 켜면 참가자 화면으로 떨어지고 자기 수양회에 못 들어갔다.
// 에뮬레이터로 흐름을 따라가다 실제로 이 상태에 빠졌다.
//
// 네 곳(구글·카카오·dev-login·/auth/me)이 같은 판단을 하므로 여기 하나만 둔다.
export function effectiveRole(storedRole, hasLeaderRow) {
  if (storedRole === 'director' || storedRole === 'admin') return storedRole;
  return hasLeaderRow ? 'admin' : 'participant';
}

// 허용할 Client ID 목록 (Web + iOS/macOS)
const allowedAudiences = [
  process.env.GOOGLE_CLIENT_ID,         // Web Client ID
  process.env.GOOGLE_IOS_CLIENT_ID,     // iOS/macOS Client ID
].filter(Boolean);

// Google ID 토큰 검증 → 자체 JWT 발급
export async function googleLogin(req, res) {
  const { idToken, accessToken } = req.body;

  if (!idToken && !accessToken) {
    return res.status(400).json({ error: 'idToken 또는 accessToken이 필요합니다' });
  }

  try {
    let googleId, email, name;

    if (idToken) {
      // 네이티브(iOS/macOS/Android): ID 토큰 검증
      const ticket = await googleClient.verifyIdToken({
        idToken,
        audience: allowedAudiences,
      });
      const payload = ticket.getPayload();
      googleId = payload.sub;
      email = payload.email;
      name = payload.name;
    } else {
      // 웹: google_sign_in 이 idToken 을 주지 않으므로 accessToken 으로 처리
      // 1) tokeninfo 로 토큰 검증 + audience 확인 (토큰 치환 공격 방지)
      const tiRes = await fetch(
        `https://oauth2.googleapis.com/tokeninfo?access_token=${encodeURIComponent(accessToken)}`
      );
      if (!tiRes.ok) throw new Error(`tokeninfo 오류: ${tiRes.status}`);
      const tokenInfo = await tiRes.json();
      if (!allowedAudiences.includes(tokenInfo.aud)) {
        throw new Error(`audience 불일치: ${tokenInfo.aud}`);
      }
      googleId = tokenInfo.sub;
      email = tokenInfo.email;
      // 2) 이름은 userinfo 로 조회 (없으면 이메일로 대체)
      const uiRes = await fetch('https://www.googleapis.com/oauth2/v3/userinfo', {
        headers: { Authorization: `Bearer ${accessToken}` },
      });
      name = uiRes.ok ? ((await uiRes.json()).name ?? email) : email;
    }

    // users 테이블에 upsert (첫 로그인 시 자동 생성)
    // 이 사람이 앱을 무슨 언어로 보는지 남긴다(056). 알림은 나중에 그 사람이
    // 없는 자리에서 만들어지므로, 그때 가서는 물어볼 수가 없다.
    const lang = pickLanguage(req.headers['accept-language']);

    const [user] = await sql`
      INSERT INTO users (google_id, email, name, ui_language)
      VALUES (${googleId}, ${email}, ${name}, ${lang})
      ON CONFLICT (google_id)
      DO UPDATE SET email = EXCLUDED.email, name = EXCLUDED.name,
                    ui_language = EXCLUDED.ui_language, updated_at = NOW()
      RETURNING id, email, name, role
    `;

    // 담당자가 이 이메일로 만들어 둔 등록을 이 계정에 붙인다(084).
    await claimInvitedRegistrations(user.id);

    // 리더 여부 확인 (기존 leaders 테이블 호환)
    const [leader] = await sql`
      SELECT id FROM leaders WHERE user_id = ${user.id}
    `;

    const role = effectiveRole(user.role, !!leader);
    const isLeader = role === 'director' || role === 'admin';

    const token = jwt.sign(
      {
        userId: user.id,
        email: user.email,
        name: user.name,
        role,
        isLeader,
        leaderId: leader?.id ?? null,
      },
      process.env.JWT_SECRET,
      { expiresIn: '24h' }
    );

    console.log(`[LOGIN] Google | userId=${user.id} email=${email} role=${role} isLeader=${isLeader}`);
    return res.json({
      token,
      user: { id: user.id, email: user.email, name: user.name, role },
      isLeader,
    });
  } catch (err) {
    console.error('Google 로그인 오류:', err);
    return res.status(401).json({ error: '인증에 실패했습니다' });
  }
}

function issueToken(user, leader) {
  const role = effectiveRole(user.role, !!leader);
  const isLeader = role === 'director' || role === 'admin';
  const token = jwt.sign(
    { userId: user.id, email: user.email, name: user.name, role, isLeader, leaderId: leader?.id ?? null },
    process.env.JWT_SECRET,
    { expiresIn: '24h' }
  );
  return { token, user: { id: user.id, email: user.email, name: user.name, role }, isLeader };
}

// 우리 앱의 번들 ID. 아이폰 앱과 맥 앱이 같은 ID 를 쓴다.
const appleAudiences = (process.env.APPLE_BUNDLE_IDS ?? 'com.ubf.ubfApp')
  .split(',').map((s) => s.trim()).filter(Boolean);

// Apple 로 로그인 (2026-11) — 애플 심사 지침 4.8
//
// users.google_id 는 NOT NULL 이라 애플 사용자는 'apple:<sub>' 로 적는다
// (dev-login 이 'dev:' 를 쓰는 것과 같은 방식).
//
// 같은 이메일로 이미 구글 계정이 있으면 **그 계정으로 들어간다.** 애플이
// 확인한 이메일일 때만이다. 한 사람이 아이폰에서는 애플로, 컴퓨터에서는
// 구글로 들어와도 등록이 둘로 갈라지지 않게 하려는 것이다.
export async function appleLogin(req, res) {
  const { identityToken, givenName, familyName } = req.body ?? {};
  if (!identityToken) return res.status(400).json({ error: 'identityToken이 필요합니다' });

  try {
    const apple = await verifyAppleToken(identityToken, { audiences: appleAudiences });
    const appleKey = `apple:${apple.sub}`;
    const lang = pickLanguage(req.headers['accept-language']);
    // 애플은 이름을 처음 한 번만 준다. 그 뒤로는 비어 온다.
    const fullName = [givenName, familyName].map((s) => String(s ?? '').trim()).filter(Boolean).join(' ') || null;

    let [user] = await sql`SELECT id, email, name, role FROM users WHERE google_id = ${appleKey}`;
    if (!user && apple.email && apple.emailVerified) {
      [user] = await sql`SELECT id, email, name, role FROM users WHERE lower(email) = lower(${apple.email})`;
    }
    if (!user) {
      // 이메일을 숨기지 않고 안 주는 경우는 드물지만, email 칸이 NOT NULL 이다.
      const email = apple.email ?? `${apple.sub}@apple.invalid`;
      [user] = await sql`
        INSERT INTO users (google_id, email, name, ui_language)
        VALUES (${appleKey}, ${email}, ${fullName ?? email.split('@')[0]}, ${lang})
        RETURNING id, email, name, role
      `;
    } else {
      await sql`UPDATE users SET ui_language = ${lang}, updated_at = NOW() WHERE id = ${user.id}`;
    }

    const [leader] = await sql`SELECT id FROM leaders WHERE user_id = ${user.id}`;
    const out = issueToken(user, leader);
    console.log(`[LOGIN] Apple | userId=${user.id} role=${out.user.role}`);
    return res.json(out);
  } catch (err) {
    console.error('Apple 로그인 오류:', err.message);
    return res.status(401).json({ error: '인증에 실패했습니다' });
  }
}

// ── 기기 열쇠 — 지문·얼굴로 로그인 (093) ─────────────────────
//
// 앱이 지문이나 얼굴을 확인한 뒤에만 기기 보안 저장소에서 열쇠를 꺼내 보낸다.
// 서버는 그 확인을 볼 수 없으므로, 열쇠 자체를 "이 기기에서 이미 로그인했던
// 사람" 의 증거로 쓴다. 그래서 원문은 저장하지 않고, 쓸 때마다 새 열쇠로
// 바꾸며(훔친 열쇠는 한 번 쓰이면 주인 쪽 것이 무효가 되어 드러난다),
// 90일 동안 안 쓰면 끝난다.

// POST /auth/device-key { deviceName } — 로그인한 사람이 이 기기에 열쇠를 받는다.
export async function deviceKeyEnroll(req, res) {
  try {
    const secret = newSecret();
    const [row] = await sql`
      INSERT INTO device_keys (user_id, key_hash, device_name, expires_at)
      VALUES (${req.user.userId}, ${hashSecret(secret)},
              ${cleanDeviceName(req.body?.deviceName)}, ${expiryFrom()})
      RETURNING id
    `;
    return res.json({ keyId: row.id, secret });
  } catch (err) {
    console.error('기기 열쇠 발급 오류:', err.message);
    return res.status(500).json({ error: '서버 오류' });
  }
}

// POST /auth/device-key/login { keyId, secret } — 로그인 표를 새로 받는다.
// 응답의 secret 이 다음에 쓸 새 열쇠다.
export async function deviceKeyLogin(req, res) {
  const { keyId, secret } = req.body ?? {};
  if (typeof keyId !== 'string' || !UUID_RE.test(keyId) || typeof secret !== 'string') {
    return res.status(401).json({ error: '인증에 실패했습니다' });
  }
  try {
    const [key] = await sql`
      SELECT k.id, k.key_hash, k.expires_at, u.id AS user_id, u.email, u.name, u.role
        FROM device_keys k JOIN users u ON u.id = k.user_id
       WHERE k.id = ${keyId}
    `;
    if (!key || !secretMatches(secret, key.key_hash)) {
      return res.status(401).json({ error: '인증에 실패했습니다' });
    }
    if (isExpired(key.expires_at)) {
      await sql`DELETE FROM device_keys WHERE id = ${key.id}`;
      return res.status(401).json({ error: '인증에 실패했습니다' });
    }
    const next = newSecret();
    // 옛 해시가 그대로일 때만 바꾼다 — 같은 열쇠로 동시에 두 번 들어오면
    // 하나만 성공한다.
    const changed = await sql`
      UPDATE device_keys
         SET key_hash = ${hashSecret(next)}, last_used_at = NOW(), expires_at = ${expiryFrom()}
       WHERE id = ${key.id} AND key_hash = ${key.key_hash}
       RETURNING id
    `;
    if (changed.length === 0) return res.status(401).json({ error: '인증에 실패했습니다' });

    const user = { id: key.user_id, email: key.email, name: key.name, role: key.role };
    const [leader] = await sql`SELECT id FROM leaders WHERE user_id = ${user.id}`;
    const out = issueToken(user, leader);
    console.log(`[LOGIN] 기기 열쇠 | userId=${user.id} role=${out.user.role}`);
    return res.json({ ...out, secret: next });
  } catch (err) {
    console.error('기기 열쇠 로그인 오류:', err.message);
    return res.status(401).json({ error: '인증에 실패했습니다' });
  }
}

// DELETE /auth/device-key { keyId, secret } — 로그아웃·끄기. 로그인 표가 이미
// 끝났어도 지울 수 있게 열쇠로 확인한다. 없거나 틀려도 같은 답을 준다.
export async function deviceKeyRevoke(req, res) {
  const { keyId, secret } = req.body ?? {};
  try {
    if (typeof keyId === 'string' && UUID_RE.test(keyId)) {
      const [key] = await sql`SELECT key_hash FROM device_keys WHERE id = ${keyId}`;
      if (key && secretMatches(secret, key.key_hash)) {
        await sql`DELETE FROM device_keys WHERE id = ${keyId}`;
      }
    }
    return res.json({ success: true });
  } catch (err) {
    console.error('기기 열쇠 삭제 오류:', err.message);
    return res.status(500).json({ error: '서버 오류' });
  }
}

const UUID_RE = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

// JWT 인증 미들웨어
export function requireAuth(req, res, next) {
  const authHeader = req.headers.authorization;

  if (!authHeader?.startsWith('Bearer ')) {
    return res.status(401).json({ error: '인증 토큰이 없습니다' });
  }

  const token = authHeader.slice(7);

  try {
    const decoded = jwt.verify(token, process.env.JWT_SECRET);
    req.user = decoded;
    next();
  } catch (err) {
    return res.status(401).json({ error: '유효하지 않은 토큰입니다' });
  }
}

// 리더(admin 이상) 전용 미들웨어 — 기존 호환용
export function requireLeader(req, res, next) {
  if (!req.user?.isLeader) {
    return res.status(403).json({ error: '관리자 권한이 필요합니다' });
  }
  next();
}

// director 전용 미들웨어
export function requireDirector(req, res, next) {
  if (req.user?.role !== 'director') {
    return res.status(403).json({ error: 'director 권한이 필요합니다' });
  }
  next();
}

// 수양회를 **만든 사람**(또는 director) 확인.
//
// requireProgramAdmin 과 다르다. 공동 관리자로 추가된 사람은 명단도 배정도
// 다 볼 수 있지만, **관리자를 더 세우거나 빼지는 못한다.** 그것까지 되면
// 한 번 들어온 사람이 다른 사람을 계속 불러들일 수 있고, 만든 사람이 그
// 사실을 모른 채 지나간다.
export async function requireProgramOwner(req, res, next) {
  const { role, userId } = req.user ?? {};
  if (!userId) return res.status(401).json({ error: '인증이 필요합니다' });
  if (role === 'director') return next();

  const programId = req.params.programId ?? req.params.id;
  if (!programId) return res.status(400).json({ error: 'programId가 없습니다' });

  try {
    const [owner] = await sql`
      SELECT 1
      FROM programs p
      JOIN leaders l ON l.id = p.leader_id
      WHERE p.id = ${programId} AND l.user_id = ${userId}
    `;
    if (!owner) {
      return res
        .status(403)
        .json({ error: '수양회를 만든 사람만 관리자를 세울 수 있습니다' });
    }
    next();
  } catch (err) {
    console.error('수양회 소유자 확인 오류:', err);
    return res.status(500).json({ error: '서버 오류' });
  }
}

// ── 공동 관리자가 맡은 분야 (059) ───────────────────────────
//
// 수양회를 만든 사람과 "모든 결정" 을 맡은 사람은 전부 본다. 나머지는
// 맡은 분야만 본다.
//

// 특정 프로그램의 admin 이상 확인 미들웨어 팩토리
// router.get('/route', requireAuth, requireProgramAdmin, handler) 형식으로 사용
// req.params.programId 또는 req.params.id 에서 프로그램 ID 추출
export async function requireProgramAdmin(req, res, next) {
  const { role, userId } = req.user ?? {};
  if (!userId) return res.status(401).json({ error: '인증이 필요합니다' });

  // director는 모든 프로그램 접근 가능
  if (role === 'director') {
    req.adminScopes = null;
    return next();
  }

  const programId = req.params.programId ?? req.params.id;
  if (!programId) return res.status(400).json({ error: 'programId가 없습니다' });

  try {
    const scopes = await scopesFor(programId, userId, role);
    if (scopes === false) {
      return res.status(403).json({ error: '해당 프로그램의 관리자 권한이 없습니다' });
    }
    // 뒤에 붙는 requireScope 가 이것을 본다. null 이면 전부.
    req.adminScopes = scopes;
    next();
  } catch (err) {
    console.error('프로그램 관리자 권한 확인 오류:', err);
    return res.status(500).json({ error: '서버 오류' });
  }
}
