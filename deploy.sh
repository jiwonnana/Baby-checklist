#!/usr/bin/env bash
# 사용법: ./deploy.sh jiwonnana/baby-checklist
# 저장소가 이미 존재할 때 index.html을 push하고 GitHub Pages를 켠 뒤 URL을 검증합니다.
set -u
REPO="${1:-jiwonnana/baby-checklist}"
OWNER="${REPO%%/*}"
NAME="${REPO##*/}"
cd "$(dirname "$0")" || exit 1

if ! gh api "/repos/$REPO" >/dev/null 2>&1; then
  echo "ERR: 저장소 $REPO 가 없습니다. GitHub에서 먼저 만들어 주세요."
  exit 2
fi

git remote remove origin 2>/dev/null
git remote add origin "https://github.com/$REPO.git"
git push -u origin main || exit 3

# Pages 활성화 (이미 켜져 있으면 409 → 무시)
gh api -X POST "/repos/$REPO/pages" \
  -f "source[branch]=main" -f "source[path]=/" >/dev/null 2>&1 \
  || gh api -X PUT "/repos/$REPO/pages" \
     -f "source[branch]=main" -f "source[path]=/" >/dev/null 2>&1

URL="https://${OWNER}.github.io/${NAME}/"
for i in $(seq 1 30); do
  code=$(curl -s -o /dev/null -w "%{http_code}" "$URL")
  echo "try $i: $code $URL"
  [ "$code" = "200" ] && { echo "OK: $URL"; exit 0; }
  sleep 5
done
echo "TIMEOUT: 페이지가 아직 200이 아닙니다. $URL"
exit 4
