-- 090: 참가자가 조·숙소 변경을 요구한다 (2026-12)
--
-- 참가자 홈의 "내 방·내 조" 아래 「변경을 요구합니다」. 두 가지를 남긴다:
--   language  말씀 공부 언어를 바꾸고 싶다 (languages 에 원하는 언어)
--   with      누구와 같이 있고 싶다 — 말씀 공부 조(about_group) 또는
--             숙소(about_room). 화면에서 조와 숙소에 버튼이 따로 있다.
--
-- "같이 있고 싶지 않다" 는 넣지 않는다(2026-12-28 담당자 결정).
--
-- buddy_requests(011)와 다르다. 그것은 상대가 보고 수락해야 하고, 수락하면
-- 자동 배정이 반드시 지킨다. 이것은 **담당자에게 보내는 부탁**이다 — 상대는
-- 모르고, 자동 배정은 보지 않는다.
--
-- 상대는 이름으로 적는다(target_name). 함께 등록한 동반자는 등록이 없어
-- 등록 id 로 가리킬 수 없다.
--
-- 주의: migrate.js 는 이력을 추적하지 않고 매 실행마다 전체를 재적용한다.
-- 모든 구문이 멱등이어야 한다.
CREATE TABLE IF NOT EXISTS change_requests (
  id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  program_id      UUID NOT NULL REFERENCES programs(id) ON DELETE CASCADE,
  registration_id UUID NOT NULL REFERENCES registrations(id) ON DELETE CASCADE,
  kind            TEXT NOT NULL CHECK (kind IN ('language', 'with')),
  about_group     BOOLEAN NOT NULL DEFAULT false,
  about_room      BOOLEAN NOT NULL DEFAULT false,
  languages       TEXT[] NOT NULL DEFAULT '{}',
  target_name     TEXT,
  note            TEXT,
  -- 담당자가 처리했는가. open → done(반영함) | dismissed(반영 안 함)
  status          TEXT NOT NULL DEFAULT 'open'
                  CHECK (status IN ('open', 'done', 'dismissed')),
  created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_change_requests_program ON change_requests(program_id);
CREATE INDEX IF NOT EXISTS idx_change_requests_registration ON change_requests(registration_id);

CREATE OR REPLACE TRIGGER change_requests_updated_at
  BEFORE UPDATE ON change_requests
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
