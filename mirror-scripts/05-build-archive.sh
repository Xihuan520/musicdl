#!/bin/bash
# 阶段5：生成离线归档附件 + SHA256SUMS（同名覆盖，不删除其他文件）
set -euo pipefail
source "$(dirname "$0")/00-env.sh"
OUT="$WORK/release-assets"; mkdir -p "$OUT"
SHA=$(git --git-dir="$BARE" rev-parse master); SHORT=${SHA:0:7}
tar czf "$OUT/musicdl-upstream-bare-$STAMP.tar.gz" -C "$WORK" "upstream-$UP_REPO.git"
REFS=$(git --git-dir="$BARE" for-each-ref --format='%(refname)' refs/heads refs/tags refs/pull | tr '\n' ' ')
git --git-dir="$BARE" bundle create "$OUT/musicdl-all-refs-$STAMP.bundle" $REFS
git --git-dir="$BARE" archive --format=tar.gz --prefix="musicdl-master-$SHORT/" -o "$OUT/musicdl-source-master-$SHORT.tar.gz" "$SHA"
tar czf "$OUT/musicdl-metadata-$STAMP.tar.gz" -C "$WORK" work/mirror
for f in "$WORK"/assets/*.zip; do ln -f "$f" "$OUT/" 2>/dev/null || cp -n "$f" "$OUT/"; done
( cd "$OUT" && find . -maxdepth 1 -type f ! -name 'SHA256SUMS.txt' -printf '%f\n' | sort | xargs sha256sum > SHA256SUMS.txt )
ls -l --block-size=1 "$OUT" | awk '{print $5, $9}'
