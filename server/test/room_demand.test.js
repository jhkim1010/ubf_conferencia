import { test } from 'node:test';
import assert from 'node:assert/strict';
import { roomDemand } from '../src/services/room_demand.js';

test('혼자 온 사람은 일반실', () => {
  assert.deepEqual(
    roomDemand({ people: [{ id: 'a', gender: 'M' }, { id: 'b', gender: 'F' }] }),
    { coupleUnits: 0, couplePeople: 0, dormPeople: 2 },
  );
});

test('이성 동반자와 한 방이면 부부실 — 동반자도 사람 수에 든다', () => {
  const r = roomDemand({
    people: [
      { id: 'a', gender: 'M', companions: [{ gender: 'F' }, { gender: null }] },
      { id: 'b', gender: 'F' },
    ],
  });
  assert.deepEqual(r, { coupleUnits: 1, couplePeople: 3, dormPeople: 1 });
});

test('같은 성별 동반자만 있으면 일반실', () => {
  const r = roomDemand({
    people: [{ id: 'a', gender: 'F', companions: [{ gender: 'F' }] }],
  });
  assert.deepEqual(r, { coupleUnits: 0, couplePeople: 0, dormPeople: 2 });
});

test('따로 등록한 부부는 가족 짝으로 묶여 한 쌍', () => {
  const r = roomDemand({
    people: [
      { id: 'a', gender: 'M' },
      { id: 'b', gender: 'F' },
      { id: 'c', gender: 'M' },
    ],
    familyEdges: [['a', 'b']],
  });
  assert.deepEqual(r, { coupleUnits: 1, couplePeople: 2, dormPeople: 1 });
});

test('명단에 없는 짝은 무시한다', () => {
  const r = roomDemand({
    people: [{ id: 'a', gender: 'M' }],
    familyEdges: [['a', 'gone']],
  });
  assert.deepEqual(r, { coupleUnits: 0, couplePeople: 0, dormPeople: 1 });
});

test('성별을 모르는 동반자만으로는 섞였다고 보지 않는다', () => {
  const r = roomDemand({
    people: [{ id: 'a', gender: 'M', companions: [{ gender: null }] }],
  });
  assert.deepEqual(r, { coupleUnits: 0, couplePeople: 0, dormPeople: 2 });
});
