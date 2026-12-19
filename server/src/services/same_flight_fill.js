// 같은 편끼리 비행 시각·공항 채우기 — 저장하는 쪽. 규칙은 same_flight_plan.js.
import { sql } from '../db.js';
import { planAirportCodes, planSameFlightFill } from './same_flight_plan.js';

/**
 * 한 수양회에서 같은 편끼리 시각을 채운다. 채운 수를 돌려준다.
 *
 * 비행 일정을 저장한 뒤에 부른다. 실패해도 저장 자체는 끝났으므로
 * 부르는 쪽은 기다리거나 오류를 넘기지 않는다(fillSameFlightLater).
 */
export async function fillSameFlightTimes(programId) {
  const rows = await sql`
    SELECT id, arrival_flight, departure_flight
      FROM registrations
     WHERE program_id = ${programId} AND cancelled_at IS NULL
  `;
  let n = 0;
  // 아르헨티나 쪽 공항(도착·출발)을 EZE·AEP 로 맞춘다. 지금도 옛 값일 때만 바꾼다.
  for (const p of planAirportCodes(rows)) {
    const res = p.col === 'arrival_flight'
      ? await sql`
          UPDATE registrations
             SET arrival_flight = jsonb_set(arrival_flight::jsonb, '{arrival_airport}', to_jsonb(${p.to}::text))
           WHERE id = ${p.id} AND arrival_flight->>'arrival_airport' = ${p.from}
          RETURNING id`
      : await sql`
          UPDATE registrations
             SET departure_flight = jsonb_set(departure_flight::jsonb, '{departure_airport}', to_jsonb(${p.to}::text))
           WHERE id = ${p.id} AND departure_flight->>'departure_airport' = ${p.from}
          RETURNING id`;
    n += res.length;
  }
  for (const p of planSameFlightFill(rows)) {
    // 칸 이름은 경로 값(text[])으로 넘긴다 — 열 이름만 갈라 쓴다. 지금도 옛 값일
    // 때만 바꾼다(그 사이 본인이 고쳤으면 그것을 둔다). 어디서 왔는지 표시를 남긴다.
    const path = `{${p.field}}`;
    const mark = `{${p.field.startsWith('scheduled_') ? 'time_source' : 'airport_source'}}`;
    const from = p.from ?? '';
    const res = p.col === 'arrival_flight'
      ? await sql`
          UPDATE registrations
             SET arrival_flight = jsonb_set(
                   jsonb_set(arrival_flight::jsonb, ${path}::text[], to_jsonb(${p.to}::text)),
                   ${mark}::text[], '"same_flight"')
           WHERE id = ${p.id} AND COALESCE(arrival_flight->>${p.field}, '') = ${from}
          RETURNING id`
      : await sql`
          UPDATE registrations
             SET departure_flight = jsonb_set(
                   jsonb_set(departure_flight::jsonb, ${path}::text[], to_jsonb(${p.to}::text)),
                   ${mark}::text[], '"same_flight"')
           WHERE id = ${p.id} AND COALESCE(departure_flight->>${p.field}, '') = ${from}
          RETURNING id`;
    n += res.length;
  }
  return n;
}

/** 저장 응답을 늦추지 않고 뒤에서 채운다. */
export function fillSameFlightLater(programId) {
  fillSameFlightTimes(programId).catch((err) =>
    console.error('같은 편 시각 채우기 오류:', err));
}
