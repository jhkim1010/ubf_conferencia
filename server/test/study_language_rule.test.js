// 말씀조 언어 규칙 (2026-12). 담당자가 정한 순서:
// 본인이 고른 언어 → 나라(미국 영어, 한국 한국어, 중남미 스페인어).
// 담당자가 채운 값(089)은 고르지 않은 것으로 본다. 못 정하면 정하지 않는다.
import { test } from 'node:test';
import assert from 'node:assert/strict';
import {
  groupLanguageOf,
  languageByCountry,
  applyGroupLanguageRule,
} from '../src/services/study_language_rule.js';
import { assignGroups } from '../src/services/assignment_engine.js';

test('본인이 고른 언어가 나라보다 먼저 — 미국에서 와도 한국어를 골랐으면 ko', () => {
  assert.equal(groupLanguageOf({ studyLanguages: ['ko'], country: 'US' }).language, 'ko');
  assert.equal(groupLanguageOf({ studyLanguages: ['es'], country: 'US' }).language, 'es');
  assert.equal(groupLanguageOf({ studyLanguages: ['en'], country: 'BR' }).language, 'en');
  assert.equal(groupLanguageOf({ studyLanguages: ['ko'], country: 'US' }).basis, 'chosen');
});

test('고르지 않았으면 나라로 — 미국 en, 한국 ko, 중남미 es', () => {
  assert.equal(groupLanguageOf({ studyLanguages: [], country: 'US' }).language, 'en');
  assert.equal(groupLanguageOf({ studyLanguages: [], country: 'KR' }).language, 'ko');
  for (const c of ['AR', 'MX', 'BO', 'BR', 'VE', 'PE', 'CR', 'PY']) {
    assert.equal(groupLanguageOf({ studyLanguages: [], country: c }).language, 'es', c);
  }
  assert.equal(groupLanguageOf({ studyLanguages: null, country: 'us' }).basis, 'country');
});

test('담당자가 채운 값(2026-12-27 의 es)은 본인 선택이 아니다', () => {
  // 한국에서 온 사람의 빈칸을 es 로 채웠어도 한국어 조다.
  assert.equal(
    groupLanguageOf({ studyLanguages: ['es'], languageAuto: true, country: 'KR' }).language,
    'ko',
  );
  assert.equal(
    groupLanguageOf({ studyLanguages: ['es'], languageAuto: true, country: 'US' }).language,
    'en',
  );
  assert.equal(
    groupLanguageOf({ studyLanguages: ['es'], languageAuto: true, country: 'AR' }).language,
    'es',
  );
});

test('여러 언어를 고른 사람은 정하지 않는다', () => {
  const r = groupLanguageOf({ studyLanguages: ['es', 'en'], country: 'MX' });
  assert.equal(r.language, null);
  assert.equal(r.undetermined, 'multiple_languages');
  // 미국에서 와도 마찬가지 — 고른 것이 나라보다 먼저다.
  assert.equal(
    groupLanguageOf({ studyLanguages: ['ko', 'en'], country: 'US' }).undetermined,
    'multiple_languages',
  );
});

test('규칙에 없는 나라에서 와서 고르지 않았으면 정하지 않는다', () => {
  for (const c of ['BZ', 'HT', 'CA', 'ES', 'JP', '', null]) {
    const r = groupLanguageOf({ studyLanguages: [], country: c });
    assert.equal(r.language, null, String(c));
    assert.equal(r.undetermined, 'other_country', String(c));
  }
  assert.equal(languageByCountry('BZ'), null);
});

test('자동 배정: 정한 사람은 그 언어 조로, 못 정한 사람은 미배정으로', () => {
  const people = [
    { id: 'us-ko', gender: 'M', age: 40, country: 'US', studyLanguages: ['ko'] },
    { id: 'us-none', gender: 'F', age: 40, country: 'US', studyLanguages: [] },
    { id: 'kr-filled', gender: 'M', age: 50, country: 'KR', studyLanguages: ['es'], languageAuto: true },
    { id: 'ar-filled', gender: 'F', age: 30, country: 'AR', studyLanguages: ['es'], languageAuto: true },
    { id: 'mx-multi', gender: 'M', age: 35, country: 'MX', studyLanguages: ['es', 'en'] },
    { id: 'bz-none', gender: 'F', age: 60, country: 'BZ', studyLanguages: [] },
  ];
  const { placeable, undetermined } = applyGroupLanguageRule(people);
  assert.deepEqual(
    undetermined,
    [
      { registrationId: 'mx-multi', reason: 'multiple_languages' },
      { registrationId: 'bz-none', reason: 'other_country' },
    ],
  );
  const groups = [
    { id: 'G-ko', studyLanguage: 'ko', ageBand: 'adulto' },
    { id: 'G-en', studyLanguage: 'en', ageBand: 'adulto' },
    { id: 'G-es', studyLanguage: 'es', ageBand: 'adulto' },
  ];
  const { assignments } = assignGroups({ groups, people: placeable, groupEdges: [], minTeamSize: 1 });
  const where = Object.fromEntries(assignments.map((a) => [a.registrationId, a.groupId]));
  assert.deepEqual(where, {
    'us-ko': 'G-ko',
    'us-none': 'G-en',
    'kr-filled': 'G-ko',
    'ar-filled': 'G-es',
  });
});

// 운영의 조는 언어만 있고 연령대(age_band)가 비어 있었다. 정확히 맞는 조만
// 찾던 엔진은 아무도 넣지 못하고 명단만 지웠다(2026-12-28 모의 실행).
test('연령대를 안 정한 조도 같은 언어면 받는다', () => {
  const groups = [
    { id: 'G-ko', studyLanguage: 'ko', ageBand: null },
    { id: 'G-es', studyLanguage: 'es', ageBand: null },
  ];
  const { placeable } = applyGroupLanguageRule([
    { id: 'a', gender: 'M', age: 40, country: 'KR', studyLanguages: [] },
    { id: 'b', gender: 'F', age: 30, country: 'AR', studyLanguages: ['es'] },
    { id: 'kid', gender: 'F', age: 9, country: 'AR', studyLanguages: ['es'] },
  ]);
  const { assignments, unplaced } = assignGroups({ groups, people: placeable, groupEdges: [], minTeamSize: 1 });
  assert.equal(unplaced.length, 0);
  const where = Object.fromEntries(assignments.map((x) => [x.registrationId, x.groupId]));
  assert.deepEqual(where, { a: 'G-ko', b: 'G-es', kid: 'G-es' });
});

test('연령대가 정확히 맞는 조가 있으면 그쪽이 먼저다', () => {
  const groups = [
    { id: 'G-es-kids', studyLanguage: 'es', ageBand: 'junior' },
    { id: 'G-es', studyLanguage: 'es', ageBand: null },
  ];
  const people = [
    { id: 'kid', gender: 'F', age: 9, studyLanguage: 'es' },
    { id: 'adult', gender: 'M', age: 40, studyLanguage: 'es' },
  ];
  const { assignments } = assignGroups({ groups, people, groupEdges: [], minTeamSize: 1 });
  const where = Object.fromEntries(assignments.map((x) => [x.registrationId, x.groupId]));
  assert.deepEqual(where, { kid: 'G-es-kids', adult: 'G-es' });
});
