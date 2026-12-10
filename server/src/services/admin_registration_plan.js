// 담당자가 대신 만드는 등록 — 본문 다듬기 (084)
//
// DB 를 쓰지 않는다. admin_registration.js 가 이것을 쓰고,
// test/admin_registration.test.js 가 지킨다.

import { cleanProfile } from './profile_edit.js';
import { normalizeEmail } from './profile_card.js';

/// 요청 본문을 다듬는다. DB 를 쓰지 않는다 — 테스트가 지킨다.
///
/// 돌려주는 것: { set, email, allowDuplicate } 또는 { error }.
export function planAdminRegistration(body) {
  const b = body ?? {};
  const profile = b.profile && typeof b.profile === 'object' ? b.profile : {};
  // 이름은 꼭 있어야 한다 — 이름 없는 등록은 명단에서 사라진다(055).
  if (typeof profile.realName !== 'string' || !profile.realName.trim()) {
    return { error: '이름을 적어 주세요' };
  }
  const { set, error } = cleanProfile(profile);
  if (error) return { error };

  let email = null;
  if (b.email != null && `${b.email}`.trim() !== '') {
    email = normalizeEmail(`${b.email}`);
    if (!email) return { error: '이메일이 올바르지 않습니다' };
  }
  return { set, email, allowDuplicate: b.allowDuplicate === true };
}

/// 이름 비교용 — 대소문자·앞뒤 공백·겹친 공백을 가리지 않는다.
export function sameNameKey(name) {
  return `${name ?? ''}`.trim().replace(/\s+/g, ' ').toLowerCase();
}
