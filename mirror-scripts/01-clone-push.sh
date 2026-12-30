#!/bin/bash
# 阶段1：裸仓库克隆 → 推送分支/标签 → PR 引用转分支（幂等，不删除远端已有分支）
set -euo pipefail
source "$(dirname "$0")/00-env.sh"
[ -d "$BARE" ] || git clone --mirror "$UP_URL" "$BARE"
git --git-dir="$BARE" remote remove target 2>/dev/null || true
git --git-dir="$BARE" remote add target "$MY_URL"
gh repo view "$MY" >/dev/null 2>&1 || gh repo create "$MY" --public \
  --description "Musicdl 完整镜像（上游 $UP）：源码/分支/标签/PR 引用/Issue 归档/Release 附件全量保留"
# 主分支与标签
git --git-dir="$BARE" fetch origin '+refs/heads/*:refs/heads/*' '+refs/tags/*:refs/tags/*' '+refs/pull/*:refs/pull/*'
git --git-dir="$BARE" push target 'refs/heads/*:refs/heads/*' 'refs/tags/*:refs/tags/*'
# PR 引用：refs/pull/N/head -> pr/N，refs/pull/N/merge -> pr/N-merge
git --git-dir="$BARE" for-each-ref --format='%(refname)' refs/pull \
  | awk -F/ '{if($4=="head") print $0":refs/heads/pr/"$3; else if($4=="merge") print $0":refs/heads/pr/"$3"-merge"}' > "$WORK/pr-refspecs.txt"
mapfile -t SPECS < "$WORK/pr-refspecs.txt"
[ ${#SPECS[@]} -gt 0 ] && git --git-dir="$BARE" push target "${SPECS[@]}"
gh api -X PATCH "repos/$MY" -f default_branch=master >/dev/null
echo "OK: branches=$(git ls-remote --heads "$MY_URL" | wc -l) refs_pull=$(git --git-dir="$BARE" for-each-ref refs/pull | wc -l)"
