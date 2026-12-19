// 같은 편끼리 비행 시각 채우기 — 편명 열쇠와 채울 것 정하기
import { test, describe } from 'node:test';
import assert from 'node:assert/strict';
import { airportKey, flightKey, planAirportCodes, planSameFlightFill } from '../src/services/same_flight_plan.js';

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
      id: 'b', col: 'arrival_flight', field: 'scheduled_arrival',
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

describe('공항 채우기', () => {
  const a = (no, when, ap) => ({ flight_no: no, scheduled_arrival: when, arrival_airport: ap });
  test('공항 이름은 코드로 모은다', () => {
    assert.equal(airportKey('Buenos aires EZE'), 'EZE');
    assert.equal(airportKey('MINISTRO PISTARINI EZEIZA'), 'EZE');
    assert.equal(airportKey('Aeroparque'), 'AEP');
    assert.equal(airportKey(''), null);
    assert.equal(airportKey('  '), null);
  });
  test('같은 편·같은 날 사람들의 공항이 하나면 빈 공항을 채운다(조 스테반)', () => {
    const plan = planSameFlightFill([
      { id: 'paulina', arrival_flight: a('OB708', '2027-01-20T13:55:00.000', 'EZE') },
      { id: 'esteban', arrival_flight: a('OB 708', '2027-01-20T13:55:00.000', '') },
    ]);
    assert.deepEqual(plan, [{ id: 'esteban', col: 'arrival_flight', field: 'arrival_airport', from: '', to: 'EZE' }]);
  });
  test('표기만 다른 같은 공항은 하나로 본다', () => {
    const plan = planSameFlightFill([
      { id: 'x', arrival_flight: a('OB708', '2027-01-20T13:55', 'Buenos aires EZE') },
      { id: 'y', arrival_flight: a('OB708', '2027-01-20T13:55', 'EZEIZA') },
      { id: 'z', arrival_flight: a('OB708', '2027-01-20T13:55', null) },
    ]);
    assert.deepEqual(plan.map((p) => [p.id, p.to]), [['z', 'EZE']]);
  });
  test('공항이 엇갈리거나 날짜가 다르면 채우지 않는다', () => {
    assert.deepEqual(planSameFlightFill([
      { id: 'x', arrival_flight: a('LA477', '2027-01-20T18:35', 'EZE') },
      { id: 'y', arrival_flight: a('LA477', '2027-01-20T18:35', 'AEP') },
      { id: 'z', arrival_flight: a('LA477', '2027-01-20T18:35', '') },
      { id: 'w', arrival_flight: a('LA477', '2027-01-21T18:35', '') },
    ]), []);
  });
  test('시각과 공항을 함께 채울 수 있다', () => {
    const plan = planSameFlightFill([
      { id: 'x', arrival_flight: a('OB708', '2027-01-20T13:55', 'EZE') },
      { id: 'y', arrival_flight: a('OB708', '2027-01-20T00:00:00.000', '') },
    ]);
    assert.deepEqual(plan.map((p) => [p.id, p.field, p.to]), [
      ['y', 'scheduled_arrival', '2027-01-20T13:55:00.000'],
      ['y', 'arrival_airport', 'EZE'],
    ]);
  });
});

describe('출발 공항 코드로 맞추기', () => {
  const dep = (id, a) => ({ id, departure_flight: a === undefined ? null : { departure_airport: a } });

  test('긴 이름과 오타를 EZE·AEP 로 바꾼다', () => {
    const out = planAirportCodes([
      dep('1', 'Ministro Pistarini, Ezeiza (EZE)'),
      dep('2', 'Aeropuerto Internacional Ministro Pistarine'),
      dep('3', 'Ministro Pistriani International Airport'),
      dep('4', 'Aeroparque Jorge Newbery'),
      dep('5', 'AEP BUENOS AIRES(AR)'),
      dep('6', 'eze Buenos Aires'),
    ]);
    assert.deepEqual(out.map((p) => [p.id, p.to]), [
      ['1', 'EZE'], ['2', 'EZE'], ['3', 'EZE'], ['4', 'AEP'], ['5', 'AEP'], ['6', 'EZE'],
    ]);
    assert.equal(out[0].from, 'Ministro Pistarini, Ezeiza (EZE)');
    assert.equal(out[0].field, 'departure_airport');
  });

  test('이미 코드이거나, 알아볼 수 없거나, 비었으면 그대로 둔다', () => {
    const out = planAirportCodes([
      dep('1', 'EZE'), dep('2', 'AEP'), dep('3', 'Buenos Aires'),
      dep('4', ''), dep('5', null), dep('6'),
    ]);
    assert.deepEqual(out, []);
  });

  test('오는 편은 도착 공항만 바꾸고, 떠나온 공항 칸은 그대로 둔다', () => {
    const out = planAirportCodes([
      { id: '1', arrival_flight: { departure_airport: 'Ezeiza', arrival_airport: 'Ministro Pistarini' } },
      { id: '2', arrival_flight: { arrival_airport: 'Aeroparque' }, departure_flight: { departure_airport: 'EZEIZA' } },
    ]);
    assert.deepEqual(out.map((p) => [p.id, p.col, p.field, p.to]), [
      ['1', 'arrival_flight', 'arrival_airport', 'EZE'],
      ['2', 'arrival_flight', 'arrival_airport', 'AEP'],
      ['2', 'departure_flight', 'departure_airport', 'EZE'],
    ]);
  });
});
