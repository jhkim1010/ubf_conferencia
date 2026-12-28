-- 091: 조·숙소 공개 (2026-12)
--
-- 담당자가 「공개」를 누르기 전에는 참석자 홈에 조와 숙소가 보이지 않는다.
-- 누른 뒤에는 수양회 이틀 전이 아니어도 바로 보인다. 손으로 조를 여러 번
-- 고치는 동안 중간 상태가 참석자에게 보이지 않게 하려는 것이다.
-- NULL 이면 공개 전. 공개를 거두면 다시 NULL.
--
-- 주의: migrate.js 는 매 실행마다 전체를 재적용한다. 멱등이어야 한다.
ALTER TABLE programs ADD COLUMN IF NOT EXISTS assignments_published_at TIMESTAMPTZ;

COMMENT ON COLUMN programs.assignments_published_at IS
  '조·숙소를 참석자에게 공개한 때. NULL 이면 공개 전(참석자 홈에 안 보임).';
