#!/usr/bin/env bash
# 把 HEAD 的 index.html 放到个人主页 https://great-router.com/。由 srv-deploy 在 main 更新后自动调用。
# 退出 0 完成；75 主站暂时没响应，下一轮再试；其他算失败，并恢复旧文件。
# 用法：./deploy.sh [--dry-run]
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")"
API=${GR_ROOT:-/srv/great-router}/new-api
LIVE=$API/public/vibe/index.html
BACKUPS=${BACKUP_DIR:-/root/backups/douyin-claude-zhenhaoyong}

if [[ "${1:-}" != --dry-run && -z "${SRV_DEPLOY:-}${DEPLOY_FORCE:-}" ]]; then
  git fetch -q origin main
  [[ "$(git rev-parse HEAD)" == "$(git rev-parse origin/main)" ]] || { echo "只部署 origin/main" >&2; exit 1; }
fi
SHA=$(git rev-parse --short=7 HEAD)
NEW=$(mktemp)
trap 'rm -f "$NEW"' EXIT
git show HEAD:index.html > "$NEW"

if cmp -s "$NEW" "$LIVE"; then echo "线上已是 $SHA 的内容"; exit 0; fi
if [[ "${1:-}" == --dry-run ]]; then echo "会更新 $LIVE"; exit 0; fi

BASE=http://127.0.0.1:$(sed -n 's/^WEB_PORT=//p' "$API/.env")
curl -fs --max-time 10 -o /dev/null -H 'Host: great-router.com' "$BASE/" || { echo "个人主页没有响应，稍后再试" >&2; exit 75; }

put() { install -d -m 755 "$(dirname "$LIVE")"; install -m 644 "$1" "$LIVE.deploy-tmp"; mv -f "$LIVE.deploy-tmp" "$LIVE"; }
BK=
if [[ -e $LIVE ]]; then
  mkdir -p "$BACKUPS"
  BK=$BACKUPS/$(date -u +%Y%m%dT%H%M%SZ)-before-$SHA.html
  cp -p "$LIVE" "$BK"
fi
put "$NEW"
if ! curl -fs --max-time 10 -H 'Host: great-router.com' "$BASE/" | cmp -s - "$NEW"; then
  if [[ -n $BK ]]; then put "$BK"; else rm -f "$LIVE"; fi
  echo "页面检查失败，已恢复旧文件" >&2
  exit 1
fi
if [[ -d $BACKUPS ]]; then
  find "$BACKUPS" -maxdepth 1 -type f -name '20*-before-*.html' -printf '%f\n' | sort -r | tail -n +11 \
    | while read -r old; do rm -f "${BACKUPS:?}/$old"; done
fi
echo "已部署 $SHA"
