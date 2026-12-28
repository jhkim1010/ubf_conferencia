// 말씀조 언어를 정하는 규칙 (2026-12)
//
// 순수 함수 — DB 비의존, 테스트 용이.
//
// 담당자가 정한 순서다:
//   1. 본인이 직접 고른 공부 언어가 먼저다. 미국에서 왔어도 한국어를 골랐으면
//      한국어 조다.
//   2. 고르지 않은 사람은 나라로 정한다 — 미국은 영어, 한국은 한국어,
//      중남미는 스페인어.
//   3. 담당자가 빈칸을 한꺼번에 채운 값(study_language_auto, 089)은 본인이
//      고른 것으로 치지 않는다. 2026-12-27 에 빈칸을 스페인어로 채운 일이
//      있었고, 그 값으로 나누면 한국에서 온 사람이 스페인어 조로 간다.
//
// **규칙으로 정해지지 않으면 정하지 않는다.** 여러 언어를 고른 사람, 그 밖의
// 나라에서 온 사람은 언어를 null 로 두고 까닭을 붙인다. 자동 배정은 이들을
// 조에 넣지 않고 미배정으로 돌려준다 — 엉뚱한 조에 조용히 넣는 것보다
// 담당자가 손으로 넣는 편이 낫다.

/// 중남미 (ISO 3166-1 alpha-2). 브라질도 넣는다 — 담당자가 브라질에서 온
/// 사람을 스페인어 조로 보냈다(2026-12-28).
///
/// 벨리즈(BZ)·아이티(HT)·가이아나(GY)·수리남(SR)은 뺀다. 지리로는 중남미지만
/// 쓰는 말이 영어·프랑스어·네덜란드어라 스페인어 조로 보낼지 담당자가
/// 정하지 않았다.
export const LATAM_COUNTRIES = new Set([
  'AR', 'BO', 'BR', 'CL', 'CO', 'CR', 'CU', 'DO', 'EC', 'GT',
  'HN', 'MX', 'NI', 'PA', 'PE', 'PR', 'PY', 'SV', 'UY', 'VE',
]);

/// 나라로 정하는 언어. 규칙에 없는 나라면 null.
export function languageByCountry(country) {
  const c = typeof country === 'string' ? country.trim().toUpperCase() : '';
  if (c === 'US') return 'en';
  if (c === 'KR') return 'ko';
  if (LATAM_COUNTRIES.has(c)) return 'es';
  return null;
}

/// 한 사람의 말씀조 언어.
///
/// 반환: { language, basis, undetermined }
///   basis        'chosen'(본인이 고름) | 'country'(나라로 정함) | null
///   undetermined 정하지 못한 까닭 — 'multiple_languages' | 'other_country' | null
export function groupLanguageOf({ studyLanguages, languageAuto, country } = {}) {
  const langs = Array.isArray(studyLanguages)
    ? [...new Set(studyLanguages.filter((l) => typeof l === 'string' && l.trim() !== '')
        .map((l) => l.trim().toLowerCase()))]
    : [];
  const chosen = langs.length > 0 && languageAuto !== true;

  if (chosen) {
    if (langs.length === 1) {
      return { language: langs[0], basis: 'chosen', undetermined: null };
    }
    // 여럿 고른 사람. 첫째가 "주 언어" 이긴 하지만, 어느 조에 앉을지는
    // 담당자가 정하기로 했다(2026-12-28).
    return { language: null, basis: null, undetermined: 'multiple_languages' };
  }

  const byCountry = languageByCountry(country);
  if (byCountry) return { language: byCountry, basis: 'country', undetermined: null };
  return { language: null, basis: null, undetermined: 'other_country' };
}

/// 자동 배정에 넣을 사람과 규칙으로 못 정한 사람을 나눈다.
///
/// people: [{id, studyLanguages, languageAuto, country, ...}]
/// 반환: { placeable: [{...p, studyLanguage}], undetermined: [{registrationId, reason}] }
///
/// placeable 의 studyLanguage 는 규칙이 정한 언어다 — 배정 엔진은 이 칸만 본다.
export function applyGroupLanguageRule(people) {
  const placeable = [];
  const undetermined = [];
  for (const p of Array.isArray(people) ? people : []) {
    const r = groupLanguageOf(p);
    if (r.language) {
      placeable.push({ ...p, studyLanguage: r.language });
    } else {
      undetermined.push({ registrationId: p.id, reason: r.undetermined });
    }
  }
  return { placeable, undetermined };
}
