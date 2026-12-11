-- 085: 특별 메시지 — 화면 전체로 띄우고 "확인했습니다"를 받는 공지 (2026-12)
--
-- 수양회 중에는 모두가 꼭 알아야 하는 것이 생긴다(단체 사진, 장소 변경,
-- 버스 시각). 보통 공지는 공지함에 쌓여 읽었는지조차 모른다. 특별 메시지는
-- 앱을 여는 순간 화면을 덮고, 본인이 확인을 눌러야 닫힌다. 담당자는 누가
-- 아직 확인하지 않았는지 본다.
--
-- 읽음(read_at)과 확인(acked_at)을 나눈다. 공지함 "모두 읽음"을 누른 사람이
-- 특별 메시지를 확인한 것으로 잡히면 안 된다.

ALTER TABLE announcements
  ADD COLUMN IF NOT EXISTS is_special BOOLEAN NOT NULL DEFAULT false;

ALTER TABLE announcement_recipients
  ADD COLUMN IF NOT EXISTS acked_at TIMESTAMPTZ;
