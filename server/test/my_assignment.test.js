import { test } from 'node:test';
import assert from 'node:assert/strict';
import { peopleExcept } from '../src/services/my_assignment.js';

// 내 방·내 조 화면의 "함께하는 사람" — 나를 빼고 이름만.
test('나를 뺀 이름만, 이름순', () => {
  const rows = [
    { key: 'r:me', name: 'Marcos' },
    { key: 'r:2', name: 'David Kim' },
    { key: 'c:9', name: 'Joy Kim' },
    { key: 'r:3', name: 'André Kim' },
  ];
  assert.deepEqual(peopleExcept(rows, ['r:me']), ['André Kim', 'David Kim', 'Joy Kim']);
});

test('동반자 줄이 나면 그 줄도 뺀다 (함께 등록했는데 따로도 등록한 사람)', () => {
  const rows = [
    { key: 'r:me', name: 'Ana' },
    { key: 'c:me-line', name: 'Ana' },
    { key: 'r:p', name: 'Pablo' },
  ];
  assert.deepEqual(peopleExcept(rows, ['r:me', 'c:me-line']), ['Pablo']);
});

test('같은 줄이 두 번 와도 한 번, 빈 이름은 뺀다', () => {
  const rows = [
    { key: 'r:1', name: 'Luis' },
    { key: 'r:1', name: 'Luis' },
    { key: 'r:2', name: '  ' },
    { key: 'r:3', name: null },
  ];
  assert.deepEqual(peopleExcept(rows, [null]), ['Luis']);
  assert.deepEqual(peopleExcept(null, []), []);
});
