// 조·숙소 변경 요구 (090) — 순수 함수, DB 비의존, 테스트 용이.
//
// 참가자가 담당자에게 남기는 부탁이다. 상대에게는 보이지 않고, 자동 배정은
// 이것을 보지 않는다(buddy_requests 와 다르다).

export const CHANGE_KINDS = ['language', 'with'];
const LANGS = new Set(['ko', 'en', 'es', 'pt']);
const MAX_TEXT = 300;

const text = (v) => (typeof v === 'string' ? v.trim().slice(0, MAX_TEXT) : '');

/// 앱이 보낸 본문을 다듬는다. 반환: { value } 또는 { error }.
export function normalizeChangeRequest(body) {
  const b = body && typeof body === 'object' ? body : {};
  const kind = CHANGE_KINDS.includes(b.kind) ? b.kind : null;
  if (!kind) return { error: 'kind' };
  const note = text(b.note) || null;

  if (kind === 'language') {
    const languages = Array.isArray(b.languages)
      ? [...new Set(b.languages.map((l) => text(l).toLowerCase()).filter((l) => LANGS.has(l)))]
      : [];
    if (languages.length === 0) return { error: 'languages' };
    // 언어는 말씀 공부에만 해당한다.
    return {
      value: { kind, aboutGroup: true, aboutRoom: false, languages, targetName: null, note },
    };
  }

  // with — 누구와 같이. 화면에서 조와 숙소에 버튼이 따로 있어 하나만 온다.
  const aboutGroup = b.aboutGroup === true;
  const aboutRoom = b.aboutRoom === true;
  if (aboutGroup === aboutRoom) return { error: 'scope' };
  const targetName = text(b.targetName);
  if (targetName === '') return { error: 'target' };
  return { value: { kind, aboutGroup, aboutRoom, languages: [], targetName, note } };
}

/// 맡은 분야(admin_scopes)로 볼 수 있는 요구인가. scopes 가 null 이면 전부.
/// 조에 관한 것은 'groups', 방에 관한 것은 'rooms' 를 맡은 사람이 본다.
export function visibleToScopes(row, scopes) {
  if (scopes == null) return true;
  const s = new Set(scopes);
  return (row.about_group && s.has('groups')) || (row.about_room && s.has('rooms'));
}
