-- 083: 공지함 — 공지를 받은 사람과 읽은 때 (2026-11)
--
-- 044 의 공지는 푸시로만 나갔다. 앱이 기기를 등록하지 않으면 아무에게도
-- 닿지 않고, 실제로 운영에서 기기 등록이 하나도 없었다. 공지를 보낸
-- 순간의 받는 사람을 적어 두고, 참가자는 앱 홈에서 자기 공지를 읽는다.
--
-- 보낸 뒤에 방을 옮겨도 그때 받은 공지는 그 사람의 것이다 — 그래서 읽을
-- 때 다시 고르지 않고 보낼 때 적는다.

CREATE TABLE IF NOT EXISTS announcement_recipients (
  announcement_id UUID NOT NULL REFERENCES announcements(id) ON DELETE CASCADE,
  registration_id UUID NOT NULL REFERENCES registrations(id) ON DELETE CASCADE,
  read_at         TIMESTAMPTZ,
  PRIMARY KEY (announcement_id, registration_id)
);

CREATE INDEX IF NOT EXISTS idx_announcement_recipients_reg
  ON announcement_recipients(registration_id);

-- recipients 는 이제 사람 수다. 기기 수는 따로 둔다.
ALTER TABLE announcements ADD COLUMN IF NOT EXISTS pushed INTEGER NOT NULL DEFAULT 0;

COMMENT ON COLUMN announcements.recipients IS
  '받은 사람 수 (083부터). 그전 행은 기기 수였다.';
COMMENT ON COLUMN announcements.pushed IS
  '푸시가 나간 기기 수 (083).';
