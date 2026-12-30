// 참가자 명단의 분반·숙소 이름 — routes/assignments.js 의 "내 방·내 조" 와
// 같은 규칙인지 본다.
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { attachPlacements } from '../src/services/roster_placement.js';

const groups = [
  { registration_id: 'r1', companion_id: null, name: '3조' },
  { registration_id: null, companion_id: 'c1', name: 'Niños' },
  { registration_id: null, companion_id: 'c9', name: '5조' },
  { registration_id: 'r3', companion_id: null, name: '7조' },
];
const rooms = [
  { registration_id: 'r1', companion_id: null, name: '302호' },
  { registration_id: null, companion_id: 'c2', name: '105호' },
  { registration_id: null, companion_id: 'c9', name: '210호' },
];

test('본인 등록의 조와 방', () => {
  const [r] = attachPlacements([{ id: 'r1', companions: [] }], groups, rooms, new Map());
  assert.equal(r.study_group_name, '3조');
  assert.equal(r.room_name, '302호');
});

test('아직 안 정한 사람은 null', () => {
  const [r] = attachPlacements([{ id: 'r2' }], groups, rooms, new Map());
  assert.equal(r.study_group_name, null);
  assert.equal(r.room_name, null);
});

test('동반자: 조는 자기 줄, 방은 같은 방이면 대표자의 방', () => {
  const [r] = attachPlacements(
    [{ id: 'r1', companions: [
      { id: 'c1', sharesRoom: true },
      { id: 'c2', sharesRoom: false },
      { id: 'c3' },
    ] }],
    groups, rooms, new Map(),
  );
  const [c1, c2, c3] = r.companions;
  assert.equal(c1.studyGroupName, 'Niños');
  assert.equal(c1.roomName, '302호');
  assert.equal(c2.studyGroupName, null);
  assert.equal(c2.roomName, '105호');
  // shares_room 을 모르면 같은 방으로 본다(기본값 true).
  assert.equal(c3.roomName, '302호');
});

test('동반자로도 적힌 등록: 조·방은 그 동반자 줄을 따른다', () => {
  const regs = [
    { id: 'r1', companions: [{ id: 'c9', sharesRoom: false }] },
    { id: 'r3', companions: [] },
  ];
  const cover = new Map([['r3', { companionId: 'c9', primaryId: 'r1', studyGroup: 'other' }]]);
  attachPlacements(regs, groups, rooms, cover);
  // 자기 등록에 7조가 남아 있어도 동반자 줄의 5조가 그 사람이다.
  assert.equal(regs[1].study_group_name, '5조');
  assert.equal(regs[1].room_name, '210호');
});

test('동반자로도 적힌 등록: 조에 안 드는 줄이면 자기 등록의 조, 같은 방이면 대표자의 방', () => {
  const regs = [
    { id: 'r1', companions: [{ id: 'c9', sharesRoom: true }] },
    { id: 'r3', companions: [] },
  ];
  const cover = new Map([['r3', { companionId: 'c9', primaryId: 'r1', studyGroup: 'none' }]]);
  attachPlacements(regs, groups, rooms, cover);
  assert.equal(regs[1].study_group_name, '7조');
  assert.equal(regs[1].room_name, '302호');
});
