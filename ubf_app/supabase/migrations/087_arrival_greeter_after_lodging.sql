-- 087: 도착 표의 맞이·픽업·수양회 이후 숙소 (2026-12)
--
-- 086 에서 마중(arrival_pickup_by)과 숙소(arrival_lodging)를 한 칸에 두었다.
-- 담당자가 원한 것은 세 가지를 따로 적는 것이다:
--   · 맞이           — 도착한 사람을 맞이할 사람 (arrival_greeter, 새로)
--   · 픽업           — 공항에서 태워 올 사람 (arrival_pickup_by, 086 그대로)
--   · 수양회 이후 숙소 — 수양회가 끝난 뒤 묵을 곳 (after_retreat_lodging, 새로)
-- arrival_lodging 은 화면에서 내린다. 운영 데이터에 값이 하나도 없었다.
-- 지우지는 않는다 — 마이그레이션에 파괴적 구문을 넣지 않는다.
--
-- 주의: migrate.js 는 이력을 추적하지 않고 매 실행마다 전체를 재적용한다.
-- 모든 구문이 멱등이어야 한다.

ALTER TABLE registrations
  ADD COLUMN IF NOT EXISTS arrival_greeter TEXT,
  ADD COLUMN IF NOT EXISTS after_retreat_lodging TEXT;
