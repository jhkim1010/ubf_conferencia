-- 093: 기기 열쇠 — 지문·얼굴로 로그인 (2026-12-31)
--
-- 로그인 표(JWT)는 24시간이면 끝나 하루가 지나면 구글·애플로 다시 들어와야
-- 했다. 휴대폰·아이패드에서 「지문·얼굴로 로그인」을 켜면 서버가 그 기기
-- 전용 열쇠를 하나 준다. 기기는 그것을 보안 저장소에 두고, 지문이나 얼굴을
-- 확인한 뒤에만 꺼내 새 로그인 표와 바꾼다.
--
-- 열쇠 원문은 저장하지 않는다 — sha256 해시만 둔다. 쓸 때마다 새 열쇠로
-- 바꾸고(옛것은 그 자리에서 무효), 90일 동안 안 쓰면 끝난다. 로그아웃하면
-- 지운다. 계정을 지우면 함께 지워진다(CASCADE).
--
-- 주의: migrate.js 는 매 실행마다 전체를 재적용한다. 멱등이어야 한다.
CREATE TABLE IF NOT EXISTS device_keys (
  id           UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id      UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  key_hash     TEXT NOT NULL,
  device_name  TEXT,
  created_at   TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  last_used_at TIMESTAMPTZ,
  expires_at   TIMESTAMPTZ NOT NULL
);

CREATE INDEX IF NOT EXISTS idx_device_keys_user ON device_keys(user_id);

COMMENT ON TABLE device_keys IS
  '지문·얼굴 로그인용 기기 열쇠. 원문은 기기에만 있고 여기에는 sha256 해시만 둔다.';
