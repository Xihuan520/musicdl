#!/bin/bash
# 阶段2：Release 附件断点续传下载；已下载且校验标记存在则跳过
set -uo pipefail
source "$(dirname "$0")/00-env.sh"
TAG="${TAG:-clitools}"
DEST="$WORK/assets"; mkdir -p "$DEST"
# 附件清单直接问 API，避免手抄文件名
gh api "repos/$UP/releases/tags/$TAG" --jq '.assets[]|.name+" "+.size' > "$WORK/asset-list.txt"
while read -r name size; do
  [ -s "$DEST/$name" ] && [ "$(stat -c%s "$DEST/$name")" = "$size" ] && { echo "SKIP $name"; continue; }
  for try in 1 2 3 4 5; do
    if curl -fL --retry 3 --retry-delay 2 --connect-timeout 20 --max-time 3600 -C - \
        -o "$DEST/$name.part" "https://github.com/$UP/releases/download/$TAG/$name"; then
      mv -f "$DEST/$name.part" "$DEST/$name"; echo "OK $name $(stat -c%s "$DEST/$name")"; break
    fi
    echo "retry $name #$try"; sleep 3
  done
done < "$WORK/asset-list.txt"
