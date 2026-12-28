-- 089: 공부 언어를 본인이 골랐는가 (2026-12)
--
-- 2026-12-27 에 담당자 요청으로, 공부 언어를 비워 둔 채 제출한 사람들의
-- study_languages 를 스페인어로 한꺼번에 채웠다. 그 뒤로는 DB 만 봐서는
-- "본인이 스페인어를 골랐다" 와 "비어 있어 채웠다" 를 가를 수 없다.
--
-- 말씀조 규칙(services/study_language_rule.js)은 본인이 고른 언어를 먼저
-- 보고, 고르지 않은 사람은 나라로 정한다. 채운 값을 본인 선택으로 치면
-- 한국에서 온 사람이 스페인어 조로 간다. 그래서 채운 값에 표시를 남긴다.
--
--   true   담당자가 채운 값 — 말씀조 규칙은 고르지 않은 것으로 본다
--   false  본인이 고른 값(또는 비어 있음)
--
-- 참가자가 등록을 고치며 언어를 **바꾸면** false 로 돌아간다(registrations.js).
-- 고치지 않고 다시 저장하면 그대로 둔다 — 앱은 저장할 때 지금 값을 그대로
-- 다시 보내므로, 그것만으로 본인이 골랐다고 볼 수 없다.
--
-- 이 파일은 칸만 만든다. 어느 등록이 채운 값인지 표시하는 것은 운영 데이터
-- 변경이라 따로 한다 — migrate.js 는 매번 전체를 다시 돌리므로 여기에
-- UPDATE 를 넣으면 나중에 본인이 고친 값까지 다시 true 가 된다.
--
-- 주의: migrate.js 는 이력을 추적하지 않고 매 실행마다 전체를 재적용한다.
-- 모든 구문이 멱등이어야 한다.
ALTER TABLE registrations
  ADD COLUMN IF NOT EXISTS study_language_auto BOOLEAN NOT NULL DEFAULT false;

COMMENT ON COLUMN registrations.study_language_auto IS
  'study_languages 를 담당자가 채웠으면 true. 말씀조 규칙은 본인이 고르지 않은 것으로 본다(089).';
