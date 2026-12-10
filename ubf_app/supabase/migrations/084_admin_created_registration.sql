-- 084: 담당자가 대신 만든 등록 (2026-12)
--
-- 앱을 쓰지 못하거나 쓰지 않는 사람(어르신, 현장 등록, 전화로만 연락하는
-- 사람)의 등록을 담당자가 만든다. 그 사람에게는 계정이 없을 수 있으므로
-- user_id 는 비워 둔다 — UNIQUE(program_id, user_id) 는 NULL 끼리 겹치지
-- 않는다.
--
-- 이메일을 알면 적어 둔다. 그 사람이 나중에 그 이메일로 로그인하면 이
-- 등록이 그 계정에 붙는다(services/admin_registration.js). 붙지 않으면
-- 본인이 새로 등록해 같은 사람이 두 번 세어진다.

ALTER TABLE registrations ADD COLUMN IF NOT EXISTS invited_email TEXT;
ALTER TABLE registrations ADD COLUMN IF NOT EXISTS created_by UUID
  REFERENCES users(id) ON DELETE SET NULL;

CREATE INDEX IF NOT EXISTS idx_registrations_invited_email
  ON registrations (lower(invited_email))
  WHERE invited_email IS NOT NULL AND user_id IS NULL;

COMMENT ON COLUMN registrations.invited_email IS
  '담당자가 대신 만든 등록의 주인 이메일. 그 이메일로 로그인하면 계정에 붙고 비워진다 (084).';
COMMENT ON COLUMN registrations.created_by IS
  '담당자가 대신 만든 등록이면 만든 사람. 본인이 한 등록은 NULL (084).';
