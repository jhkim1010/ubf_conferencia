#!/usr/bin/env bash
# ubf.coolsistema.com 배포
#
#   ./deploy.sh              웹 + API 배포
#   ./deploy.sh --web        웹만
#   ./deploy.sh --api        API 만
#   ./deploy.sh --check      현재 배포 상태만 확인
#
# 전제: SSH 키로 deploy@62.72.7.245 접속 가능, 서버 초기 설정 완료
#       (초기 설정은 deploy/bootstrap.sh 참조 — 한 번만 실행)
#
# 이 서버에는 다른 서비스가 여럿 돌고 있다. 이 스크립트는 /srv/ubf 와
# ubf-api 서비스, ubf vhost 만 다루며 그 밖은 건드리지 않는다.

set -uo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
export PATH="/opt/homebrew/bin:$PATH"

HOST="${UBF_HOST:-deploy@62.72.7.245}"
REMOTE=/srv/ubf
DOMAIN=ubf.coolsistema.com

DO_WEB=1; DO_API=1; CHECK_ONLY=0
for a in "$@"; do
  case "$a" in
    --web)   DO_API=0 ;;
    --api)   DO_WEB=0 ;;
    --check) CHECK_ONLY=1 ;;
  esac
done

say() { echo "▸ $1"; }

status() {
  ssh -o BatchMode=yes "$HOST" '
    echo "  API   : $(systemctl is-active ubf-api 2>/dev/null)"
    echo "  health: $(curl -s --max-time 3 http://127.0.0.1:3100/health || echo 실패)"
    echo "  웹    : $(ls /srv/ubf/web/main.dart.js 2>/dev/null >/dev/null && stat -c %y /srv/ubf/web/main.dart.js | cut -d. -f1 || echo 없음)"
  '
  echo "  공개  : $(curl -s -o /dev/null -w '%{http_code}' --max-time 8 "https://$DOMAIN/" 2>/dev/null)"
  echo "  API공개: $(curl -s --max-time 8 "https://$DOMAIN/api/health" 2>/dev/null)"
}

if [ "$CHECK_ONLY" = "1" ]; then say "현재 상태"; status; exit 0; fi

# ── 웹 ────────────────────────────────────────────────────────
# API_BASE_URL 을 /api 로 박는다. 같은 도메인이라 상대 경로면 충분하고
# CORS 도 필요 없다. 기본값(localhost:3000)으로 빌드하면 사용자 브라우저가
# 자기 PC 를 호출해 아무것도 동작하지 않는다.
#
# --pwa-strategy=none: 서비스 워커를 만들지 않는다. 배포 후 코드를 고쳐도
# 브라우저가 옛 번들을 계속 보여주는 문제를 원천 차단한다.
#
# --no-tree-shake-icons: 아이콘 글꼴을 줄이지 않고 통째로 싣는다. 줄이면
# 빌드마다 글꼴 내용이 달라지는데, nginx 가 글꼴을 7일 캐시하게 보내므로
# 사용자 브라우저는 옛 글꼴을 계속 쓴다. 그러면 새로 넣은 아이콘이 빈칸으로
# 그려진다(2026-12, 참가자 표의 "등록 대신 만들기" 버튼이 그랬다).
if [ "$DO_WEB" = "1" ]; then
  say "웹 빌드 (API_BASE_URL=/api, 서비스 워커 없음)"
  ( cd "$ROOT/ubf_app" && flutter build web --release \
      --pwa-strategy=none \
      --no-tree-shake-icons \
      --dart-define=API_BASE_URL=/api ) || exit 1

  # 글꼴은 7일 캐시되므로 내용이 바뀌면 주소도 바꿔야 브라우저가 새로 받는다.
  # 아이콘 글꼴 이름에 내용 해시를 붙이고 FontManifest.json(캐시 안 함)을 고친다.
  # 이 글꼴을 가리키는 곳은 FontManifest.json 하나뿐이다.
  ( cd "$ROOT/ubf_app/build/web/assets" || exit 1
    f=fonts/MaterialIcons-Regular.otf
    [ -f "$f" ] || { echo "아이콘 글꼴이 없습니다: $f"; exit 1; }
    h=$(md5 -q "$f" 2>/dev/null || md5sum "$f" | cut -c1-32)
    h=${h:0:10}
    mv "$f" "fonts/MaterialIcons-Regular.$h.otf" || exit 1
    sed -i.bak "s#fonts/MaterialIcons-Regular.otf#fonts/MaterialIcons-Regular.$h.otf#" FontManifest.json || exit 1
    rm -f FontManifest.json.bak
    grep -q "MaterialIcons-Regular.$h.otf" FontManifest.json || { echo "FontManifest 갱신 실패"; exit 1; }
  ) || exit 1

  say "웹 전송"
  rsync -az --delete -e ssh "$ROOT/ubf_app/build/web/" "$HOST:$REMOTE/web/" || exit 1
fi

# ── API ───────────────────────────────────────────────────────
if [ "$DO_API" = "1" ]; then
  say "API 전송"
  # .env 는 서버에만 있고 전송하지 않는다. node_modules 도 서버에서 설치한다.
  rsync -az --delete \
    --exclude node_modules --exclude .env --exclude '.env.*' \
    -e ssh "$ROOT/server/" "$HOST:$REMOTE/api/" || exit 1

  # systemd 유닛도 함께 맞춘다.
  #
  # 지금까지는 보내지 않아서 저장소와 서버가 갈라져 있었다. 서버 유닛의
  # ReadWritePaths 에 /srv/ubf/media 가 빠져 있었고, 그래서 사진·PDF 업로드가
  # 500 으로 떨어졌다 — 저장소만 고쳐서는 아무 일도 일어나지 않는다.
  # 달라졌을 때만 넣고 daemon-reload 한다.
  if ! ssh -o BatchMode=yes "$HOST" 'cat /etc/systemd/system/ubf-api.service' 2>/dev/null \
       | diff -q - "$ROOT/deploy/ubf-api.service" >/dev/null 2>&1; then
    say "systemd 유닛 갱신"
    scp -o BatchMode=yes "$ROOT/deploy/ubf-api.service" "$HOST:/tmp/ubf-api.service" >/dev/null || exit 1
    ssh -o BatchMode=yes "$HOST" '
      sudo cp /tmp/ubf-api.service /etc/systemd/system/ubf-api.service
      rm -f /tmp/ubf-api.service
      sudo systemctl daemon-reload
    ' || exit 1
  fi

  say "의존성 설치 + 재시작"
  ssh -o BatchMode=yes "$HOST" '
    cd /srv/ubf/api && npm ci --omit=dev --silent 2>&1 | tail -3
    sudo systemctl restart ubf-api
    sleep 3
  ' || exit 1
fi

echo ""
say "결과"
status
echo ""
echo "  https://$DOMAIN"
