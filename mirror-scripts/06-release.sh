#!/bin/bash
# 阶段6：创建/更新 clitools Release 并上传全部附件（--clobber 同名覆盖，异名保留）
set -euo pipefail
source "$(dirname "$0")/00-env.sh"
TAG="${TAG:-clitools}"; OUT="$WORK/release-assets"
if gh release view "$TAG" --repo "$MY" >/dev/null 2>&1; then
  RID=$(gh api "repos/$MY/releases/tags/$TAG" --jq .id)
  gh api -X PATCH "repos/$MY/releases/$RID" -f body="$(cat "$WORK/release-body.md")" >/dev/null
else
  gh release create "$TAG" --repo "$MY" --title "Command Line Tools in Musicdl" --notes-file "$WORK/release-body.md"
fi
for f in "$OUT"/*; do
  gh release upload "$TAG" --repo "$MY" "$f" --clobber || echo "UPLOAD FAILED: $f"
done
gh api "repos/$MY/releases/tags/$TAG" --jq '.assets[]|"\(.size) \(.name)"'
