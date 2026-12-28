// 조·숙소 변경 요구(090). 담당자에게 남기는 부탁 — 언어 바꾸기, 누구와 같이.
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { normalizeChangeRequest, visibleToScopes } from '../src/services/change_request.js';

test('언어 바꾸기: 고른 언어만, 말씀 공부에 대한 것', () => {
  const { value } = normalizeChangeRequest({ kind: 'language', languages: ['KO', 'xx', 'en', 'ko'] });
  assert.deepEqual(value.languages, ['ko', 'en']);
  assert.equal(value.aboutGroup, true);
  assert.equal(value.aboutRoom, false);
  assert.equal(normalizeChangeRequest({ kind: 'language', languages: [] }).error, 'languages');
});

test('누구와 같이: 조 또는 숙소 하나, 이름이 있어야 한다', () => {
  const g = normalizeChangeRequest({ kind: 'with', aboutGroup: true, targetName: '  Ana Chun ' });
  assert.deepEqual(
    { k: g.value.kind, g: g.value.aboutGroup, r: g.value.aboutRoom, t: g.value.targetName },
    { k: 'with', g: true, r: false, t: 'Ana Chun' },
  );
  const r = normalizeChangeRequest({ kind: 'with', aboutRoom: true, targetName: 'Luis' });
  assert.equal(r.value.aboutRoom, true);
  assert.equal(normalizeChangeRequest({ kind: 'with', targetName: 'Luis' }).error, 'scope');
  assert.equal(
    normalizeChangeRequest({ kind: 'with', aboutGroup: true, aboutRoom: true, targetName: 'Luis' }).error,
    'scope',
  );
  assert.equal(normalizeChangeRequest({ kind: 'with', aboutRoom: true, targetName: ' ' }).error, 'target');
});

test('"같이 있고 싶지 않다" 는 받지 않는다 (2026-12-28 결정)', () => {
  assert.equal(normalizeChangeRequest({ kind: 'avoid', aboutGroup: true, targetName: 'X' }).error, 'kind');
  assert.equal(normalizeChangeRequest(null).error, 'kind');
});

test('메모는 다듬고 길이를 자른다', () => {
  const { value } = normalizeChangeRequest({
    kind: 'with', aboutRoom: true, targetName: 'Luis', note: `  ${'a'.repeat(500)} `,
  });
  assert.equal(value.note.length, 300);
});

test('담당자는 맡은 분야의 요구만 본다', () => {
  const group = { about_group: true, about_room: false };
  const room = { about_group: false, about_room: true };
  assert.equal(visibleToScopes(group, null), true);
  assert.equal(visibleToScopes(room, null), true);
  assert.equal(visibleToScopes(group, ['groups']), true);
  assert.equal(visibleToScopes(room, ['groups']), false);
  assert.equal(visibleToScopes(room, ['rooms', 'transport']), true);
  assert.equal(visibleToScopes(group, ['transport']), false);
});
