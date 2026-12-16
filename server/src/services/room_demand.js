// 방 수요 — 부부·가족실이 필요한 사람과 일반실(단체실)에 드는 사람 (2026-12)
//
// 숙소 배정 화면 위에 "부부실 요청 몇 명 · 일반실 몇 명" 을 보이기 위한 셈이다.
// 담당자가 방을 몇 개 만들어야 하는지는 이 숫자로 갈린다.
//
// 따로 "부부실을 원합니다" 를 묻는 칸은 없다. 대신 **한 방에 함께 드는 묶음에
// 남녀가 섞여 있으면** 부부·가족실이 필요하다 — 단체실은 성별로 나뉘기
// 때문이다. 묶음은:
//   · 등록자 + 그와 한 방을 쓰는 동반자(069, shares_room)
//   · 동행(가족)으로 수락된 짝(022), 따로 등록한 가족(separateFamilyEdges)
// 같은 성별끼리의 가족(어머니와 딸 등)은 단체실에 함께 들 수 있으므로 일반실로 센다.
// 성별을 모르는 동반자는 섞였는지 판단에서 뺀다(사람 수에는 넣는다).
//
// DB 도 HTTP 도 쓰지 않는다. test/room_demand.test.js 로 그대로 확인한다.

import { connectedComponents } from './assignment_engine.js';

/// people: [{ id, gender, companions: [{ gender }] }]
///   id 는 방에 드는 단위의 id — 등록 id 또는 'c:<동반자 id>'.
///   companions 는 그 사람과 한 방을 쓰는 동반자만.
/// familyEdges: [[idA, idB], ...]
/// 반환: { coupleUnits, couplePeople, dormPeople }
export function roomDemand({ people, familyEdges = [] }) {
  const list = Array.isArray(people) ? people : [];
  const byId = new Map(list.map((p) => [p.id, p]));
  const units = connectedComponents(
    list.map((p) => p.id),
    (Array.isArray(familyEdges) ? familyEdges : []).filter(
      ([a, b]) => byId.has(a) && byId.has(b),
    ),
  );
  let coupleUnits = 0;
  let couplePeople = 0;
  let dormPeople = 0;
  for (const unit of units) {
    const genders = new Set();
    let n = 0;
    for (const id of unit) {
      const p = byId.get(id);
      const comps = Array.isArray(p.companions) ? p.companions : [];
      n += 1 + comps.length;
      for (const g of [p.gender, ...comps.map((c) => c?.gender)]) {
        if (g === 'M' || g === 'F') genders.add(g);
      }
    }
    if (genders.size > 1) {
      coupleUnits += 1;
      couplePeople += n;
    } else {
      dormPeople += n;
    }
  }
  return { coupleUnits, couplePeople, dormPeople };
}
