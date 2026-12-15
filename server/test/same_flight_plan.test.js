// 같은 편끼리 비행 시각 채우기 — 편명 열쇠와 채울 것 정하기
import { test, describe } from 'node:test';
import assert from 'node:assert/strict';
import { flightKey, planSameFlightFill } from '../src/services/same_flight_plan.js';

describe('flightKey', () => {
  test('표기가 달라도 같은 편이면 같은 열쇠', () => {
    assert.equal(flightKey('LATAM - LA 477'), 'LA477');
    assert.equal(flightKey('la 477'), 'LA477');
    assert.equal(flightKey('LA477'), 'LA477');
    assert.equal(flightKey('DL0114'), 'DL114');
    assert.equal(flightKey('G3 7640'), 'G37640');
    assert.equal(flightKey('OB 701'), 'OB701');
  });
  test('항공사 코드가 없으면 열쇠가 없다', () => {
    assert.equal(flightKey('542'), null);
    assert.equal(flightKey('9302418458201'), null);
    assert.equal(flightKey(''), null);
    assert.equal(flightKey(null), null);
  });
});

const arr = (no, when) => ({ flight_no: no, scheduled_arrival: when });

describe('planSameFlightFill', () => {
  test('같은 날 같은 편에 아는 시각이 하나면 자정을 그것으로', () => {
    const plan = planSameFlightFill([
      { id: 'a', arrival_flight: arr('LA 477', '2027-01-20T18:35:00.000') },
      { id: 'b', arrival_flight: arr('LATAM - LA477', '2027-01-20T00:00:00.000') },
    ]);
    assert.deepEqual(plan, [{
      id: 'b', col: 'arrival_flight', key: 'scheduled_arrival',
      from: '2027-01-20T00:00:00.000', to: '2027-01-20T18:35:00.000',
    }]);
  });
  test('날짜가 다르면 채우지 않는다', () => {
    assert.deepEqual(planSameFlightFill([
      { id: 'a', arrival_flight: arr('LA477', '2027-01-20T18:35') },
      { id: 'b', arrival_flight: arr('LA477', '2027-01-21T00:00:00.000') },
    ]), []);
  });
  test('같은 편에 시각이 엇갈리면 채우지 않는다', () => {
    assert.deepEqual(planSameFlightFill([
      { id: 'a', arrival_flight: arr('LA477', '2027-01-20T18:35') },
      { id: 'c', arrival_flight: arr('LA477', '2027-01-20T19:00') },
      { id: 'b', arrival_flight: arr('LA477', '2027-01-20T00:00:00.000') },
    ]), []);
  });
  test('출발도 같은 규칙, 다리끼리 섞이지 않는다', () => {
    const plan = planSameFlightFill([
      { id: 'a', departure_flight: { flight_no: 'AM29', scheduled_departure: '2027-01-26T23:55:00.000' },
        arrival_flight: arr('AM29', '2027-01-26T00:00:00.000') },
      { id: 'b', departure_flight: { flight_no: 'AM 29', scheduled_departure: '2027-01-26T00:00:00.000' } },
    ]);
    assert.deepEqual(plan.map((p) => [p.id, p.col, p.to]),
      [['b', 'departure_flight', '2027-01-26T23:55:00.000']]);
  });
  test('편명이 없거나 시각 모양이 아니면 건너뛴다', () => {
    assert.deepEqual(planSameFlightFill([
      { id: 'a', arrival_flight: arr('', '2027-01-20T18:35') },
      { id: 'b', arrival_flight: arr('', '2027-01-20T00:00:00.000') },
      { id: 'c', arrival_flight: arr('LA477', 'mañana') },
      { id: 'd', arrival_flight: null },
    ]), []);
  });
});
