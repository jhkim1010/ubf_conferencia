// 참석 취소·되살리기(076) · 환불 표시와 기록(082)
//
// 본인이 하든 담당자가 하든 **같은 일**이어야 한다. 둘이 따로 구현되면
// 한쪽만 방을 비우는 식으로 어긋난다. 기록도 여기서만 쌓는다 — 라우트마다
// 따로 적으면 어느 한 길에서 빠진다.
import { sql } from '../db.js';
import {
  normalizeCancelReason,
  normalizeCancelReasonCode,
  cancelActorRole,
} from './cancel_reason.js';

/**
 * 기록 한 줄을 남긴다(082). 트랜잭션 안의 client 로 부른다 — 취소는 됐는데
 * 기록이 빠지는 일이 없게.
 *
 * "누가" 는 그때의 이름과 자리를 적어 둔다. 나중에 공동 관리자에서 빠지거나
 * 계정을 지워도 기록은 그대로 읽혀야 한다.
 */
export async function logCancelEvent(
  client,
  { registrationId, action, byUserId, reasonCode = null, reason = null, amount = null },
) {
  const { rows } = await client.query(
    `SELECT r.program_id,
            ($2::uuid IS NOT DISTINCT FROM r.user_id) AS is_self,
            EXISTS (SELECT 1 FROM programs p JOIN leaders l ON l.id = p.leader_id
                     WHERE p.id = r.program_id AND l.user_id = $2::uuid) AS is_owner,
            EXISTS (SELECT 1 FROM program_admins pa
                     WHERE pa.program_id = r.program_id AND pa.user_id = $2::uuid) AS is_co_admin,
            (SELECT name FROM users WHERE id = $2::uuid) AS by_name
       FROM registrations r WHERE r.id = $1`,
    [registrationId, byUserId ?? null],
  );
  const who = rows[0];
  if (!who) return;
  await client.query(
    `INSERT INTO registration_cancel_log
       (registration_id, program_id, action, by_user_id, by_name, by_role,
        reason_code, reason, amount)
     VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9)`,
    [
      registrationId,
      who.program_id,
      action,
      byUserId ?? null,
      who.by_name ?? null,
      byUserId
        ? cancelActorRole({
            isSelf: who.is_self,
            isOwner: who.is_owner,
            isCoAdmin: who.is_co_admin,
          })
        : null,
      reasonCode,
      reason,
      amount,
    ],
  );
}

/**
 * 참석을 취소한다.
 *
 * 행은 남긴다 — 입금 기록과 적어 둔 내용이 그대로 있어야 환불을 판단하고,
 * 마음을 바꿨을 때 다시 적지 않아도 된다.
 *
 * **방·말씀조·배차 자리는 비운다.** 그 자리는 실제로 남는 침대와 좌석이다.
 * 남겨 두면 담당자는 오지 않을 사람 몫을 계속 잡아 둔다. 함께 오던 동반자
 * (따로 등록하지 못하는 아기 등, 069)의 자리도 같이 비운다.
 * 되살려도 자리는 돌아오지 않는다 — 그사이 다른 사람이 들어갔을 수 있다.
 *
 * 이미 취소된 등록이면 아무것도 하지 않고 null 을 준다.
 */
export async function cancelRegistration({ registrationId, byUserId, reason, reasonCode }) {
  const text = normalizeCancelReason(reason);
  const code = normalizeCancelReasonCode(reasonCode);
  return sql.transaction(async (client) => {
    const { rows } = await client.query(
      `UPDATE registrations
          SET cancelled_at = NOW(), cancelled_by = $2, cancel_reason = $3,
              cancel_reason_code = $4, updated_at = NOW()
        WHERE id = $1 AND cancelled_at IS NULL
        RETURNING id, program_id, real_name, bible_name, cancelled_at`,
      [registrationId, byUserId ?? null, text, code],
    );
    const row = rows[0];
    if (!row) return null;

    const companions = `SELECT id FROM companions WHERE registration_id = $1`;
    await client.query(
      `DELETE FROM room_assignments
        WHERE registration_id = $1 OR companion_id IN (${companions})`,
      [registrationId],
    );
    await client.query(
      `DELETE FROM run_assignments
        WHERE registration_id = $1 OR companion_id IN (${companions})`,
      [registrationId],
    );
    await client.query(
      `DELETE FROM group_members
        WHERE registration_id = $1 OR companion_id IN (${companions})`,
      [registrationId],
    );
    // 방장·조장이었다면 그 자리를 비운다(010·046).
    await client.query(
      `UPDATE rooms SET leader_registration_id = NULL WHERE leader_registration_id = $1`,
      [registrationId],
    );
    await client.query(
      `UPDATE groups SET leader_registration_id = NULL WHERE leader_registration_id = $1`,
      [registrationId],
    );
    await logCancelEvent(client, {
      registrationId,
      action: 'cancel',
      byUserId,
      reasonCode: code,
      reason: text,
    });
    return row;
  });
}

/**
 * 취소를 되돌린다. 취소 전의 제출 여부는 그대로 남아 있다.
 *
 * [action] 은 기록에 남는 말이다 — 담당자가 되살린 것(restore)과 본인이
 * 다시 제출한 것(resubmit)을 나눠 본다.
 */
export async function restoreRegistration(registrationId, byUserId = null, action = 'restore') {
  return sql.transaction(async (client) => {
    const { rows } = await client.query(
      `UPDATE registrations
          SET cancelled_at = NULL, cancelled_by = NULL, cancel_reason = NULL,
              cancel_reason_code = NULL, updated_at = NOW()
        WHERE id = $1 AND cancelled_at IS NOT NULL
        RETURNING id, program_id, submitted`,
      [registrationId],
    );
    const row = rows[0];
    if (!row) return null;
    await logCancelEvent(client, { registrationId, action, byUserId });
    return row;
  });
}

/**
 * 환불함 표시(082). amount 가 null 이면 표시를 거둔다.
 *
 * 돈이 실제로 오가는 것은 담당자가 따로 한다. 여기는 "돌려줬다" 는 사실과
 * 그 금액·때·사람을 남겨, 참가자와 다른 담당자가 같은 것을 보게 한다.
 */
export async function markRefund({ registrationId, byUserId, amount }) {
  return sql.transaction(async (client) => {
    const undo = amount === null;
    const { rows } = await client.query(
      undo
        ? `UPDATE registrations
              SET refunded_at = NULL, refunded_amount = NULL, refunded_by = NULL,
                  updated_at = NOW()
            WHERE id = $1 AND refunded_at IS NOT NULL
            RETURNING id, refunded_at, refunded_amount`
        : `UPDATE registrations
              SET refunded_at = NOW(), refunded_amount = $2, refunded_by = $3,
                  updated_at = NOW()
            WHERE id = $1 AND cancelled_at IS NOT NULL
            RETURNING id, refunded_at, refunded_amount`,
      undo ? [registrationId] : [registrationId, amount, byUserId ?? null],
    );
    const row = rows[0];
    if (!row) return null;
    await logCancelEvent(client, {
      registrationId,
      action: undo ? 'refund_undo' : 'refund',
      byUserId,
      amount: undo ? null : amount,
    });
    return row;
  });
}
