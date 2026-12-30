// 참가자 명단에 붙이는 분반(말씀조)·숙소 이름(2026-12).
//
// 담당자가 명단 한 표에서 누가 몇 조, 몇 호인지 바로 보게 한다. 찾는 규칙은
// 참가자 화면의 "내 방·내 조"(routes/assignments.js myRoomAndGroup)와 같다 —
// 두 화면이 다르게 보이면 담당자와 참가자가 서로 다른 답을 듣는다.
//
//   - 대표자가 동반자로 함께 등록한 사람이 자기 계정으로도 등록했으면
//     (companion_cover.js) 방·조에서는 그 동반자 줄이 그 사람이다.
//       조: 동반자 줄이 조에 들면(same·other) 그 줄의 조.
//       방: 대표자와 같은 방을 쓰면 대표자의 방, 아니면 그 줄의 방.
//   - 자기 줄이 없는 동반자: 조는 그 동반자 줄의 것. 방은 대표자와 같은 방을
//     쓰면(shares_room) 대표자의 방, 아니면 그 동반자 줄의 방.
//
// DB 를 안 쓴다 — 라우트가 읽어 넘긴다. test/roster_placement.test.js 로 본다.

/// 행들을 등록 id·동반자 id 로 찾는 표로 만든다.
function index(rows) {
  const byReg = new Map();
  const byCompanion = new Map();
  for (const row of Array.isArray(rows) ? rows : []) {
    if (row.registration_id) byReg.set(row.registration_id, row.name ?? null);
    if (row.companion_id) byCompanion.set(row.companion_id, row.name ?? null);
  }
  return { byReg, byCompanion };
}

/// 명단의 등록들에 분반·숙소 이름을 적는다(제자리에서 고친다).
///
/// registrations: 명단 행들. companions 에 { id, sharesRoom } 가 있다.
/// groupRows: [{ registration_id, companion_id, name }] — 조 이름.
/// roomRows:  [{ registration_id, companion_id, name }] — 방 이름.
/// cover: loadCoverMap 의 결과 (등록 id → { companionId, primaryId, studyGroup }).
///
/// 등록에는 study_group_name·room_name, 동반자에는 studyGroupName·roomName.
/// 아직 안 정했으면 null.
export function attachPlacements(registrations, groupRows, roomRows, cover) {
  const groups = index(groupRows);
  const rooms = index(roomRows);
  const covers = cover instanceof Map ? cover : new Map();

  // 동반자 id → 그 동반자가 대표자와 같은 방을 쓰는가.
  const sharesRoom = new Map();
  for (const r of registrations ?? []) {
    for (const c of r.companions ?? []) {
      if (c?.id) sharesRoom.set(c.id, c.sharesRoom !== false);
    }
  }

  for (const r of registrations ?? []) {
    const cv = covers.get(r.id);
    if (cv) {
      const viaCompanion = cv.studyGroup === 'same' || cv.studyGroup === 'other';
      r.study_group_name = viaCompanion
        ? (groups.byCompanion.get(cv.companionId) ?? null)
        : (groups.byReg.get(r.id) ?? null);
      r.room_name = sharesRoom.get(cv.companionId) === false
        ? (rooms.byCompanion.get(cv.companionId) ?? null)
        : (rooms.byReg.get(cv.primaryId) ?? null);
    } else {
      r.study_group_name = groups.byReg.get(r.id) ?? null;
      r.room_name = rooms.byReg.get(r.id) ?? null;
    }

    for (const c of r.companions ?? []) {
      if (!c?.id) continue;
      c.studyGroupName = groups.byCompanion.get(c.id) ?? null;
      c.roomName = c.sharesRoom === false
        ? (rooms.byCompanion.get(c.id) ?? null)
        : (rooms.byReg.get(r.id) ?? null);
    }
  }
  return registrations;
}
