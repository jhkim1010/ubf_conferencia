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
  { col: 'arrival_flight', key: 'scheduled_arrival', airport: 'arrival_airport' },
  { col: 'departure_flight', key: 'scheduled_departure', airport: 'departure_airport' },
];

/**
 * 공항을 비교용으로. 사람마다 'EZE' · 'Buenos aires EZE' · 'MINISTRO PISTARINI
 * EZEIZA' 처럼 적는다. 부에노스아이레스의 두 공항은 코드로 모으고, 나머지는
 * 적힌 그대로(대문자) 비교한다. 비었으면 null.
 */
export function airportKey(raw) {
  if (typeof raw !== 'string' || raw.trim() === '') return null;
  const s = raw.toUpperCase();
  // 'Pistarine' · 'Pistriani' 같은 오타도 있다.
  if (/\bEZE\b|EZEIZA|PISTARI|PISTRIA/.test(s)) return 'EZE';
  if (/\bAEP\b|AEROPARQUE|NEWBERY/.test(s)) return 'AEP';

  return s.trim().replace(/\s+/g, ' ');
}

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
 * 돌려주는 것: [{ id, col, field, from, to }] — field 는 바꿀 칸
 * (시각 칸 또는 공항 칸), from 은 지금 값, to 는 넣을 값.
 *
 * - 시각: 자정(모름)인 사람에게, 같은 편·같은 날의 아는 시각이 딱 하나일 때.
 * - 공항(2026-12): 비어 있는 사람에게, 같은 편·같은 날 사람들이 적은 공항이
 *   한 곳으로 모일 때. 그 공항의 코드(EZE·AEP)나 적힌 이름을 넣는다.
 */
export function planSameFlightFill(rows) {
  const out = [];
  for (const { col, key, airport } of LEGS) {
    const times = new Map(); // 'LA477|2027-01-20' → Set(시각)
    const airports = new Map(); // 같은 열쇠 → Set(공항 열쇠)
    const people = [];
    for (const r of rows) {
      const f = r[col];
      if (!f || typeof f !== 'object') continue;
      const fk = flightKey(f.flight_no);
      const p = partsOf(f[key]);
      if (!fk || !p) continue;
      const k = `${fk}|${p.day}`;
      const ap = airportKey(f[airport]);
      people.push({ id: r.id, k, day: p.day, when: f[key], time: p.time, ap, apRaw: f[airport] });
      if (p.time !== '00:00') {
        if (!times.has(k)) times.set(k, new Set());
        times.get(k).add(p.time);
      }
      if (ap) {
        if (!airports.has(k)) airports.set(k, new Set());
        airports.get(k).add(ap);
      }
    }
    for (const u of people) {
      if (u.time === '00:00') {
        const ts = times.get(u.k);
        if (ts && ts.size === 1) {
          const [t] = ts;
          out.push({ id: u.id, col, field: key, from: u.when, to: `${u.day}T${t}:00.000` });
        }
      }
      if (!u.ap) {
        const as = airports.get(u.k);
        if (as && as.size === 1) {
          const [a] = as;
          out.push({ id: u.id, col, field: airport, from: u.apRaw ?? null, to: a });
        }
      }
    }
  }

  return out;
}

/**
 * 아르헨티나 쪽 공항을 코드로(2026-12) — 오는 편의 도착 공항, 돌아가는 편의
 * 출발 공항. 'Ministro Pistarini, Ezeiza (EZE)' → 'EZE', 'Aeroparque Jorge
 * Newbery' → 'AEP'. 두 공항 중 어디인지 알아볼 수 없는 값('Buenos Aires')이나
 * 빈 값은 그대로 둔다.
 *
 * rows: [{ id, arrival_flight, departure_flight }]
 * 돌려주는 것: [{ id, col, field, from, to }] — planSameFlightFill 과 같은 모양.
 */
const LOCAL_AIRPORTS = [
  { col: 'arrival_flight', field: 'arrival_airport' },
  { col: 'departure_flight', field: 'departure_airport' },
];

export function planAirportCodes(rows) {
  const out = [];
  for (const { col, field } of LOCAL_AIRPORTS) {
    for (const r of rows) {
      const f = r[col];
      if (!f || typeof f !== 'object') continue;
      const raw = f[field];
      const code = airportKey(raw);
      if ((code === 'EZE' || code === 'AEP') && raw !== code) {
        out.push({ id: r.id, col, field, from: raw, to: code });
      }
    }
  }
  return out;
}
