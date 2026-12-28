-- 092: 조의 나이 상한 (2026-12)
--
-- 어린이 조(Niños)는 만 12세까지다. max_age 가 있는 조에는 자동 배정이
-- 나이가 그 이하로 **적혀 있는** 사람만 넣는다 — 나이를 모르는 사람은
-- 넣지 않는다(어른이 어린이 조에 드는 쪽을 피한다).
-- 손으로 옮기는 것은 막지 않는다. NULL 이면 상한 없음.
--
-- 주의: migrate.js 는 매 실행마다 전체를 재적용한다. 멱등이어야 한다.
ALTER TABLE groups ADD COLUMN IF NOT EXISTS max_age INTEGER;

DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_constraint WHERE conname = 'groups_max_age_range'
  ) THEN
    ALTER TABLE groups
      ADD CONSTRAINT groups_max_age_range
      CHECK (max_age IS NULL OR (max_age > 0 AND max_age < 150));
  END IF;
END $$;

COMMENT ON COLUMN groups.max_age IS
  '자동 배정이 이 조에 넣는 나이 상한(이하). NULL 이면 없음. 나이를 모르면 넣지 않는다.';
