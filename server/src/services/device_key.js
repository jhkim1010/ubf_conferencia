// 기기 열쇠 — 지문·얼굴로 로그인(093). DB 없이 시험할 수 있는 부분만 둔다.
import crypto from 'node:crypto';

// 안 쓰고 이만큼 지나면 끝난다. 쓸 때마다 다시 이만큼 늘어난다.
export const KEY_TTL_DAYS = 90;

// 기기에 줄 열쇠 원문. 32바이트 난수 — 짐작으로 맞힐 수 없다.
export function newSecret() {
  return crypto.randomBytes(32).toString('base64url');
}

// DB 에는 이것만 둔다. 원문이 새어 나가지 않으면 DB 가 새도 열쇠로 못 쓴다.
export function hashSecret(secret) {
  return crypto.createHash('sha256').update(String(secret)).digest('hex');
}

// 길이가 다르거나 형식이 틀려도 예외 없이 false. 비교는 시간 일정.
export function secretMatches(secret, keyHash) {
  if (typeof secret !== 'string' || !secret || typeof keyHash !== 'string') return false;
  const a = Buffer.from(hashSecret(secret), 'hex');
  const b = Buffer.from(keyHash, 'hex');
  return a.length === b.length && crypto.timingSafeEqual(a, b);
}

export function expiryFrom(now = new Date()) {
  return new Date(now.getTime() + KEY_TTL_DAYS * 24 * 60 * 60 * 1000);
}

// 날짜로 못 읽으면 끝난 것으로 본다.
export function isExpired(expiresAt, now = new Date()) {
  const t = new Date(expiresAt).getTime();
  return !Number.isFinite(t) || t <= now.getTime();
}

// 기기 이름은 사람이 알아보라고 둘 뿐이다. 길이만 자른다.
export function cleanDeviceName(raw) {
  const s = String(raw ?? '').replace(/\s+/g, ' ').trim();
  return s ? s.slice(0, 80) : null;
}
