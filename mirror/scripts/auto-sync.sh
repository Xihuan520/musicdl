#!/usr/bin/env bash
# 定时自动同步入口：串行跑 run.sh 里的所有 JOB，带文件锁、日志与结果汇总。
# 只增不删：不删除任何远端分支、标签、Release 或资产；日志按天累积不自动清理。
set -uo pipefail
BASE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LOGDIR="${MIRROR_LOGDIR:-$HOME/mirror-logs}"
mkdir -p "$LOGDIR"
LOCK="$LOGDIR/.auto-sync.lock"

exec 9>"$LOCK"
if ! flock -n 9; then
  echo "[$(date -Is)] another auto-sync is running, skip" | tee -a "$LOGDIR/auto-sync.log"
  exit 0
fi

TS=$(date -u +%Y%m%dT%H%M%SZ)
LOG="$LOGDIR/auto-sync-$TS.log"
SUMMARY="$LOGDIR/last-run.json"

echo "[$(date -Is)] auto-sync start (host=$(hostname))" | tee -a "$LOGDIR/auto-sync.log"
: > "$LOG"

# 逐 JOB 调用 run.sh，任一失败不影响其他 JOB
declare -a RESULTS=()
FAIL=0
i=0
while IFS= read -r job; do
  [ -z "$job" ] && continue
  i=$((i+1))
  up=$(echo "$job" | awk '{print $1"/"$2}')
  tgt=$(echo "$job" | awk '{print $3"/"$4}')
  echo "----- JOB $i: $up -> $tgt -----" | tee -a "$LOG"
  if ONLY_IDX=$i bash "$BASE/run.sh" >>"$LOG" 2>&1; then
    RESULTS+=("{\"job\":$i,\"upstream\":\"$up\",\"target\":\"$tgt\",\"rc\":0}")
  else
    RESULTS+=("{\"job\":$i,\"upstream\":\"$up\",\"target\":\"$tgt\",\"rc\":1}")
    FAIL=1
  fi
done < <(grep -E '^"' "$BASE/run.sh" | sed -E 's/^"(.*)"$/\1/')

{
  printf '{"ts":"%s","host":"%s","fail":%d,"jobs":[' "$(date -Is)" "$(hostname)" "$FAIL"
  first=1
  for r in "${RESULTS[@]}"; do
    [ $first -eq 1 ] || printf ','
    printf '%s' "$r"; first=0
  done
  printf ']}\n'
} > "$SUMMARY"

# 失败时追加到 failures 汇总（供排查；不覆盖旧记录）
if [ "$FAIL" -ne 0 ]; then
  printf '{"ts":"%s","summary":"%s","log":"%s"}\n' "$(date -Is)" "$SUMMARY" "$LOG" >> "$LOGDIR/failures.jsonl"
fi

echo "[$(date -Is)] auto-sync done fail=$FAIL log=$LOG" | tee -a "$LOGDIR/auto-sync.log"
exit $FAIL
