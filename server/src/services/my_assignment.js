// 참가자 본인의 방·조 화면에 보일 "함께하는 사람" (2026-12)
//
// 순수 함수 — DB 비의존, 테스트 용이.
//
// 방과 조에는 등록한 사람('r:<id>')과 함께 등록한 동반자('c:<id>')가 함께
// 든다. 화면에는 나를 뺀 나머지 이름만 보인다. 연락처 등 다른 정보는 주지
// 않는다 — 같은 방·같은 조라는 것만으로 알아도 되는 것은 이름이다.

/// rows: [{key, name}], self: 나를 가리키는 key 들.
/// 반환: 나를 뺀 이름들. 같은 사람이 두 줄로 와도 한 번만, 이름순.
export function peopleExcept(rows, self) {
  const mine = new Set((self ?? []).filter(Boolean));
  const seen = new Set();
  const out = [];
  for (const r of Array.isArray(rows) ? rows : []) {
    if (!r || mine.has(r.key) || seen.has(r.key)) continue;
    const name = typeof r.name === 'string' ? r.name.trim() : '';
    if (name === '') continue;
    seen.add(r.key);
    out.push(name);
  }
  return out.sort((a, b) => a.localeCompare(b));
}
