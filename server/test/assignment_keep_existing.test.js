// 자동 배정은 이미 조에 든 사람을 옮기지 않는다(2026-12-28 담당자 결정).
// 담당자가 손으로 짠 조가 자동 배정 한 번에 사라지던 것을 막는다.
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { assignGroups } from '../src/services/assignment_engine.js';

const groups = [
  { id: 'ko', studyLanguage: 'ko', ageBand: null },
  { id: 'es1', studyLanguage: 'es', ageBand: null },
  { id: 'es2', studyLanguage: 'es', ageBand: null },
];
const P = (id, lang, extra = {}) => ({ id, gender: 'M', age: 40, studyLanguage: lang, ...extra });

test('이미 든 사람은 결과에 없다 — 새 사람만 넣는다', () => {
  const people = [P('old1', 'es'), P('old2', 'ko'), P('new1', 'es')];
  const existing = [
    // 언어와 다른 조에 손으로 넣은 사람도 그대로다.
    { groupId: 'ko', person: people[0] },
    { groupId: 'es1', person: people[1] },
  ];
  const { assignments } = assignGroups({ groups, people, groupEdges: [], minTeamSize: 1, existing });
  assert.deepEqual(assignments.map((a) => a.registrationId), ['new1']);
});

test('조 크기에 이미 든 사람을 센다 — 새 사람은 작은 조로', () => {
  const olds = ['a', 'b', 'c'].map((x) => P(x, 'es'));
  const solo = P('d', 'es');
  const people = [...olds, solo, P('new', 'es')];
  const existing = [
    ...olds.map((p) => ({ groupId: 'es1', person: p })),
    { groupId: 'es2', person: solo },
  ];
  const { assignments } = assignGroups({ groups, people, groupEdges: [], minTeamSize: 1, existing });
  assert.deepEqual(assignments, [{ groupId: 'es2', registrationId: 'new' }]);
});

test('짝이 이미 조에 있으면 그 조로 따라간다 (언어가 달라도)', () => {
  const people = [P('rep', 'ko'), P('c:spouse', 'es')];
  const existing = [{ groupId: 'ko', person: people[0] }];
  const { assignments } = assignGroups({
    groups, people, groupEdges: [['rep', 'c:spouse']], minTeamSize: 1, existing,
  });
  assert.deepEqual(assignments, [{ groupId: 'ko', registrationId: 'c:spouse' }]);
});

test('모두 이미 들어 있으면 아무것도 하지 않는다', () => {
  const people = [P('x', 'es'), P('y', 'ko')];
  const existing = [
    { groupId: 'es2', person: people[0] },
    { groupId: 'ko', person: people[1] },
  ];
  const r = assignGroups({ groups, people, groupEdges: [['x', 'y']], minTeamSize: 1, existing });
  assert.deepEqual(r.assignments, []);
  assert.deepEqual(r.unplaced, []);
});

test('existing 을 안 주면 예전처럼 전부 넣는다', () => {
  const people = [P('a', 'es'), P('b', 'ko')];
  const { assignments } = assignGroups({ groups, people, groupEdges: [], minTeamSize: 1 });
  assert.equal(assignments.length, 2);
});

// ── 빈 조 빼기, 어린이 조 나이 상한 (2026-12-28 결정) ──────────────
const g2 = [
  { id: 'es1', studyLanguage: 'es', ageBand: null },
  { id: 'esEmpty', studyLanguage: 'es', ageBand: null },
  { id: 'ninos', studyLanguage: 'es', ageBand: null, maxAge: 12 },
];
const seed = [
  { groupId: 'es1', person: P('a1', 'es') },
  { groupId: 'es1', person: P('a2', 'es') },
  { groupId: 'es1', person: P('a3', 'es') },
  { groupId: 'ninos', person: P('k1', 'es', { age: 8 }) },
];
const run2 = (fresh, edges = []) =>
  assignGroups({
    groups: g2,
    people: [...seed.map((e) => e.person), ...fresh],
    groupEdges: edges,
    minTeamSize: 1,
    existing: seed,
  });

test('빈 조에는 넣지 않는다 — 사람이 있는 조에만', () => {
  const { assignments } = run2([P('n1', 'es'), P('n2', 'es'), P('n3', 'es')]);
  assert.ok(assignments.every((a) => a.groupId !== 'esEmpty'));
});

test('아무도 조에 없으면(처음 돌릴 때) 빈 조도 쓴다', () => {
  const { assignments } = assignGroups({
    groups: g2, people: [P('x', 'es'), P('y', 'es')], groupEdges: [], minTeamSize: 1, existing: [],
  });
  assert.equal(assignments.length, 2);
});

test('어린이 조: 12세는 들어갈 수 있고, 13세·어른·나이 모름은 안 들어간다', () => {
  const { assignments, unplaced } = run2([
    P('c12', 'es', { age: 12 }),
    P('c13', 'es', { age: 13 }),
    P('adult', 'es', { age: 40 }),
    P('noage', 'es', { age: null }),
  ]);
  const at = Object.fromEntries(assignments.map((a) => [a.registrationId, a.groupId]));
  // 12세는 어린이 조에 들 수 있다 — 여기서는 어린이 조가 더 작아서 들어간다.
  // 상한은 "넘으면 안 넣는다" 일 뿐, 12세 이하를 어린이 조로 끌어오지는 않는다.
  assert.equal(at.c12, 'ninos');
  assert.equal(at.c13, 'es1');
  assert.equal(at.adult, 'es1');
  assert.equal(at.noage, 'es1');
  assert.deepEqual(unplaced, []);
});

test('어린이 조의 아이와 짝인 부모가 새로 와도 어린이 조에 넣지 않는다', () => {
  const { assignments, unplaced } = run2([P('mom', 'es', { age: 38 })], [['k1', 'mom']]);
  assert.deepEqual(assignments, []);
  assert.deepEqual(unplaced.map((u) => u.registrationId), ['mom']);
});

// ── 어린이는 언제나 어린이 조 (2026-12-28 결정) ───────────────────
import { withChildrenRescued, fitsChildGroup } from '../src/services/assignment_engine.js';

test('12세 이하 새 사람은 언어·조 인원과 관계없이 어린이 조로', () => {
  // 어린이 조가 가장 크게 만들어 둔다 — 크기로 고르면 안 간다.
  const big = ['k2', 'k3', 'k4', 'k5'].map((x) => ({ groupId: 'ninos', person: P(x, 'es', { age: 6 }) }));
  const { assignments } = assignGroups({
    groups: g2,
    people: [...seed, ...big].map((e) => e.person).concat([
      P('koKid', 'ko', { age: 10 }),
      P('esKid', 'es', { age: 12 }),
      P('baby', null, { age: 1 }),
    ]),
    groupEdges: [],
    minTeamSize: 1,
    existing: [...seed, ...big],
  });
  const at = Object.fromEntries(assignments.map((a) => [a.registrationId, a.groupId]));
  assert.deepEqual(at, { koKid: 'ninos', esKid: 'ninos', baby: 'ninos' });
});

test('부모와 짝이어도 아이는 어린이 조, 부모는 어른 조', () => {
  const { assignments } = run2([P('dad', 'es', { age: 40 }), P('kid', 'es', { age: 7 })], [['dad', 'kid']]);
  const at = Object.fromEntries(assignments.map((a) => [a.registrationId, a.groupId]));
  assert.equal(at.kid, 'ninos');
  assert.equal(at.dad, 'es1');
});

test('이미 조에 있는 아이는 옮기지 않는다', () => {
  const adultGroupKid = { groupId: 'es1', person: P('stay', 'es', { age: 9 }) };
  const { assignments } = assignGroups({
    groups: g2,
    people: [...seed, adultGroupKid].map((e) => e.person),
    groupEdges: [],
    minTeamSize: 1,
    existing: [...seed, adultGroupKid],
  });
  assert.deepEqual(assignments, []);
});

test('여러 언어를 고른 어린이도 되살려 어린이 조로 — 어른·나이 모름은 그대로 미정', () => {
  const everyone = [
    { id: 'multiKid', age: 8 },
    { id: 'multiAdult', age: 30 },
    { id: 'multiNoAge', age: null },
  ];
  const undetermined = everyone.map((p) => ({ registrationId: p.id, reason: 'multiple_languages' }));
  const r = withChildrenRescued(g2, everyone, [], undetermined);
  assert.deepEqual(r.people.map((p) => p.id), ['multiKid']);
  assert.deepEqual(r.undetermined.map((u) => u.registrationId), ['multiAdult', 'multiNoAge']);
  assert.equal(fitsChildGroup(g2, { age: 13 }), false);
  // 어린이 조에 상한을 안 넣었으면 어린이 규칙은 돌지 않는다.
  assert.equal(fitsChildGroup([{ id: 'x', maxAge: null }], { age: 5 }), false);
});
