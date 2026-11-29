-- 082: 참석 취소 — 이유 고르기, 환불 표시, 기록 (2026-11)
--
-- 076 은 취소를 표시로만 남겼다. 마지막으로 누가 취소했는지는 cancelled_by
-- 에 있지만, 되살리면 지워지고 다시 취소하면 덮인다. "누가 취소했다가
-- 누가 되살렸는지" 를 물으면 답할 길이 없었다. 담당자와 공동 관리자가 여럿
-- 손대는 일이라, 일어난 일을 지우지 않고 쌓는다.

-- 이유를 글로만 받으면 "몇 명이 비자 때문에 못 오나" 를 셀 수 없다.
-- 고르는 칸을 따로 둔다. 값은 서버(cancel_reason.js)가 거른다.
ALTER TABLE registrations ADD COLUMN IF NOT EXISTS cancel_reason_code TEXT;

-- 낸 돈을 돌려줬는가. 담당자가 "환불함" 을 누를 때 남는다. 참가자 카드에도
-- 보여 준다 — 돌려받았는지 묻는 연락이 담당자에게 몰린다.
ALTER TABLE registrations ADD COLUMN IF NOT EXISTS refunded_at TIMESTAMPTZ;
ALTER TABLE registrations ADD COLUMN IF NOT EXISTS refunded_amount NUMERIC(10, 2);
ALTER TABLE registrations
  ADD COLUMN IF NOT EXISTS refunded_by UUID REFERENCES users(id) ON DELETE SET NULL;

COMMENT ON COLUMN registrations.cancel_reason_code IS
  '취소 이유 — health · schedule · cost · visa · family · other (082)';
COMMENT ON COLUMN registrations.refunded_at IS
  '취소한 사람에게 낸 돈을 돌려준 때. NULL 이면 아직이다(082)';

-- 일어난 일을 쌓는다. 고치거나 지우지 않는다.
--
-- by_name 은 그때의 이름을 그대로 적는다 — 계정을 지운 사람(075)도 기록에서
-- 누구였는지 보여야 한다. by_role 도 그때의 것이다: self(본인) · owner(만든
-- 사람) · co_admin(공동 관리자) · director.
CREATE TABLE IF NOT EXISTS registration_cancel_log (
  id               UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  registration_id  UUID NOT NULL REFERENCES registrations(id) ON DELETE CASCADE,
  program_id       UUID NOT NULL REFERENCES programs(id) ON DELETE CASCADE,
  action           TEXT NOT NULL
                   CHECK (action IN ('cancel', 'restore', 'resubmit', 'refund', 'refund_undo')),
  by_user_id       UUID REFERENCES users(id) ON DELETE SET NULL,
  by_name          TEXT,
  by_role          TEXT,
  reason_code      TEXT,
  reason           TEXT,
  amount           NUMERIC(10, 2),
  created_at       TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_cancel_log_program
  ON registration_cancel_log (program_id, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_cancel_log_registration
  ON registration_cancel_log (registration_id, created_at DESC);

-- 이미 취소돼 있는 등록은 기록이 없다. 076 이 남긴 것으로 한 줄씩 채운다.
-- 다시 돌려도 이미 있는 것은 건너뛴다.
INSERT INTO registration_cancel_log
  (registration_id, program_id, action, by_user_id, by_name, by_role, reason, created_at)
SELECT r.id, r.program_id, 'cancel', r.cancelled_by, u.name,
       CASE WHEN r.cancelled_by IS NOT DISTINCT FROM r.user_id THEN 'self' END,
       r.cancel_reason, r.cancelled_at
  FROM registrations r
  LEFT JOIN users u ON u.id = r.cancelled_by
 WHERE r.cancelled_at IS NOT NULL
   AND NOT EXISTS (
     SELECT 1 FROM registration_cancel_log l
      WHERE l.registration_id = r.id AND l.action = 'cancel'
   );
