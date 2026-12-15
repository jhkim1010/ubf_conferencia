// 같은 편으로 오는 사람끼리 비행 시각을 채운다(2026-12) — 무엇을 채울지 정하는 쪽.
// DB 없이 시험하려고 저장하는 쪽(same_flight_fill.js)과 나눴다.
//
// 시각은 현지 벽시계 문자열('2027-01-20T18:35:00.000')이고, 자정(00:00)은
// "시각을 모름" 이다(FlightMoment). 편명은 있는데 시각을 모르는 사람이 많다.
// 같은 날 같은 편으로 오는 사람 중 한 명이라도 시각을 적었으면 나머지도
// 그 시각이다 — 담당자가 한 명만 고치면 같은 편 전원이 맞춰진다.
//
// 같은 편·같은 날에 서로 다른 시각이 둘 이상 적혀 있으면 채우지 않는다.
// 어느 쪽이 맞는지 모르는 채 퍼뜨리면 틀린 시각이 여러 줄로 늘어난다.

const LEGS = [
  { col: 'arrival_flight', key: 'scheduled_arrival' },
  { col: 'departure_flight', key: 'scheduled_departure' },
];

/**
 * 편명을 비교용 열쇠로. 'LATAM - LA 477' · 'LA477' · 'la 477' → 'LA477',
 * 'DL0114' → 'DL114', 'G3 7640' → 'G37640'.
 * 항공사 코드가 없는 숫자('542')나 항공권 번호는 null — 다른 항공사의
 * 같은 숫자와 섞이면 안 된다.
 */
export function flightKey(raw) {
  if (typeof raw !== 'string') return null;
  const s = raw.toUpperCase().replace(/[^A-Z0-9]/g, '');
  const m = s.match(/([A-Z][A-Z0-9]|[0-9][A-Z])(\d{1,4})$/);
  if (!m) return null;
  // 앞이 숫자로 끝나는 코드(G3)는 그 숫자가 편명에 붙어 보이지 않게 위에서 잡힌다.
  // 편명 앞의 0 은 뜻이 없다(DL0114 = DL114).
  return `${m[1]}${String(Number(m[2]))}`;
}

/** 'YYYY-MM-DDTHH:mm…' 에서 날짜와 시각. 모양이 아니면 null. */
function partsOf(when) {
  if (typeof when !== 'string') return null;
  const m = when.match(/^(\d{4}-\d{2}-\d{2})T(\d{2}:\d{2})/);
  return m ? { day: m[1], time: m[2] } : null;
}

/**
 * 채울 것을 정한다(순수 함수 — DB 없이 시험한다).
 *
 * rows: [{ id, arrival_flight, departure_flight }]
 * 돌려주는 것: [{ id, col, key, from, to }] — from 은 지금 값(자정),
 * to 는 넣을 값. 같은 편·같은 날에 알려진 시각이 딱 하나일 때만.
 */
export function planSameFlightFill(rows) {
  const out = [];
  for (const { col, key } of LEGS) {
    const known = new Map(); // 'LA477|2027-01-20' → Set(시각)
    const unknown = [];
    for (const r of rows) {
      const f = r[col];
      if (!f || typeof f !== 'object') continue;
      const fk = flightKey(f.flight_no);
      const p = partsOf(f[key]);
      if (!fk || !p) continue;
      const k = `${fk}|${p.day}`;
      if (p.time === '00:00') {
        unknown.push({ id: r.id, k, day: p.day, from: f[key] });
      } else {
        if (!known.has(k)) known.set(k, new Set());
        known.get(k).add(p.time);
      }
    }
    for (const u of unknown) {
      const times = known.get(u.k);
      if (!times || times.size !== 1) continue;
      const [t] = times;
      out.push({ id: u.id, col, key, from: u.from, to: `${u.day}T${t}:00.000` });
    }
  }
  return out;
}

