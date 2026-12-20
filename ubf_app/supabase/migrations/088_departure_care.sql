-- 088: 출발 표의 공항 이동·특이사항 (2026-12)
--
-- 도착 표에 맞이·픽업·수양회 이후 숙소를 적듯(086·087), 돌아가는 편에도
-- 담당자가 적을 칸을 둔다:
--   · 공항까지 — 공항까지 데려다 줄 사람 (departure_driver)
--   · 특이사항 — 그 밖에 알아 둘 것 (departure_note)
-- 수양회 이후 숙소는 087 의 after_retreat_lodging 을 출발 표에서도 함께 쓴다.
--
-- 주의: migrate.js 는 이력을 추적하지 않고 매 실행마다 전체를 재적용한다.
-- 모든 구문이 멱등이어야 한다.

ALTER TABLE registrations
  ADD COLUMN IF NOT EXISTS departure_driver TEXT,
  ADD COLUMN IF NOT EXISTS departure_note TEXT;
