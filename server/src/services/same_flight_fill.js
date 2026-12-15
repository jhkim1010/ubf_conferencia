// 같은 편끼리 비행 시각 채우기 — 저장하는 쪽. 규칙은 same_flight_plan.js.
import { sql } from '../db.js';
import { planSameFlightFill } from './same_flight_plan.js';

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
  for (const p of planSameFlightFill(rows)) {
    // 식별자는 보간할 수 없다 — 다리는 둘뿐이라 갈라 쓴다. 지금도 자정일
    // 때만 바꾼다(그 사이 본인이 고쳤으면 그것을 둔다).
    const res = p.col === 'arrival_flight'
      ? await sql`
          UPDATE registrations
             SET arrival_flight = jsonb_set(
                   jsonb_set(arrival_flight::jsonb, '{scheduled_arrival}', to_jsonb(${p.to}::text)),
                   '{time_source}', '"same_flight"')
           WHERE id = ${p.id} AND arrival_flight->>'scheduled_arrival' = ${p.from}
          RETURNING id`
      : await sql`
          UPDATE registrations
             SET departure_flight = jsonb_set(
                   jsonb_set(departure_flight::jsonb, '{scheduled_departure}', to_jsonb(${p.to}::text)),
                   '{time_source}', '"same_flight"')
           WHERE id = ${p.id} AND departure_flight->>'scheduled_departure' = ${p.from}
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
