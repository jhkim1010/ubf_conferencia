// 담당자가 대신 만드는 등록 (084, 2026-12)
//
// 앱을 쓰지 못하는 사람의 등록을 담당자가 만든다. 여기서는 이름과 이메일만
// 받고, 나머지(비행·동반자·투어·입금)는 명단의 편집 창이 기존 길로 채운다.
// 한 화면에 다 넣으면 등록 규칙이 두 벌이 된다.
//
// 이메일을 주면:
//   - 그 이메일의 계정이 이미 있으면 바로 그 계정의 등록으로 만든다.
//   - 없으면 invited_email 로 적어 두고, 그 사람이 로그인할 때 붙인다
//     ([claimInvitedRegistrations]).
//
// **같은 이름의 등록이 이미 있으면 묻는다.** 본인이 이미 등록했는데 담당자가
// 또 만들면 같은 사람이 두 번 세어지고 참가비도 두 번 붙는다.

import { sql } from '../db.js';
import { sameNameKey } from './admin_registration_plan.js';

// 본문 다듬기는 DB 없이 돌아야 테스트할 수 있어 따로 둔다.
export { planAdminRegistration, sameNameKey } from './admin_registration_plan.js';

/// 수양회 [programId] 에 [plan] 대로 등록을 만든다.
///
/// 돌려주는 것:
///   { id }                       만들었다
///   { conflict: 'account', id }  그 계정은 이미 등록이 있다 — 그것을 연다
///   { conflict: 'name', id }     같은 이름의 등록이 있다 — 그래도 만들지 묻는다
export async function createAdminRegistration(programId, plan, adminUserId) {
  const { set, email, allowDuplicate } = plan;

  let userId = null;
  if (email) {
    const [user] = await sql`
      SELECT id FROM users WHERE lower(email) = ${email}
    `;
    if (user) {
      const [mine] = await sql`
        SELECT id FROM registrations
         WHERE program_id = ${programId} AND user_id = ${user.id}
      `;
      if (mine) return { conflict: 'account', id: mine.id };
      userId = user.id;
    }
  }

  if (!allowDuplicate) {
    const [twin] = await sql`
      SELECT id FROM registrations
       WHERE program_id = ${programId}
         AND counts_as_participant(real_name, submitted, cancelled_at)
         AND lower(regexp_replace(btrim(real_name), '\\s+', ' ', 'g'))
             = ${sameNameKey(set.real_name)}
       LIMIT 1
    `;
    if (twin) return { conflict: 'name', id: twin.id };
  }

  const [row] = await sql`
    INSERT INTO registrations (
      program_id, user_id, invited_email, created_by,
      real_name, bible_name, country, branch, gender, age, phone,
      food_requirements, fee_tier, submitted
    ) VALUES (
      ${programId}, ${userId}, ${userId ? null : email}, ${adminUserId ?? null},
      ${set.real_name}, ${set.bible_name ?? null}, ${set.country ?? null},
      ${set.branch ?? null}, ${set.gender ?? null}, ${set.age ?? null},
      ${set.phone ?? null}, ${set.food_requirements ?? null},
      ${set.fee_tier ?? 'basic'},
      -- 담당자가 만든 것은 받은 등록이다. 제출 전으로 두면 명단 셈에서 빠진다.
      true
    )
    RETURNING id
  `;
  return { id: row.id };
}

/// 로그인한 [userId] 의 이메일로 담당자가 만들어 둔 등록을 그 계정에 붙인다.
///
/// 그 수양회에 이 계정의 등록이 이미 있으면 붙이지 않는다 — 한 계정에 등록은
/// 수양회마다 하나다(UNIQUE). 그때는 담당자가 둘 중 하나를 취소해야 한다.
/// 실패해도 로그인은 막지 않는다. 붙인 수를 돌려준다.
export async function claimInvitedRegistrations(userId) {
  if (!userId) return 0;
  try {
    const rows = await sql`
      UPDATE registrations r
         SET user_id = u.id, invited_email = NULL, updated_at = NOW()
        FROM users u
       WHERE u.id = ${userId}
         AND r.user_id IS NULL
         AND r.invited_email IS NOT NULL
         AND lower(r.invited_email) = lower(u.email)
         AND NOT EXISTS (
           SELECT 1 FROM registrations o
            WHERE o.program_id = r.program_id AND o.user_id = u.id
         )
      RETURNING r.id
    `;
    return rows.length;
  } catch (err) {
    console.error('대신 만든 등록 붙이기 오류:', err);
    return 0;
  }
}
