#!/usr/bin/env bash
# 安装/更新镜像自动同步的 crontab 条目（幂等，保留用户已有条目，不删除其他任务）。
# 用法：bash install-cron.sh [部署目录] [分钟] [小时]
#   默认部署目录 ~/mirror-automation，时间每天 03:17（本地时区）
set -euo pipefail
BASE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DEPLOY="${1:-$HOME/mirror-automation}"
MIN="${2:-17}"
HOUR="${3:-3}"
MARK="# musicdl-mirror-auto"

mkdir -p "$DEPLOY"
# 部署运行时副本：脚本与入口
cp -f "$BASE"/run.sh "$BASE"/git_sync.sh "$BASE"/mirror.py "$BASE"/auto-sync.sh "$DEPLOY"/
[ -f "$BASE/archive-extras.py" ] && cp -f "$BASE/archive-extras.py" "$DEPLOY/" || true
chmod +x "$DEPLOY"/*.sh

ENTRY="$MIN $HOUR * * * /usr/bin/flock -n $DEPLOY/.cron.lock bash $DEPLOY/auto-sync.sh >/dev/null 2>&1 $MARK"

# 读取现有 crontab（无则空），过滤掉旧标记行后追加新行
CUR="$(crontab -l 2>/dev/null | grep -v "$MARK" || true)"
printf '%s\n%s\n' "$CUR" "$ENTRY" | sed '/^$/d' | crontab -

echo "installed crontab:"; crontab -l | sed -n '1,20p'
echo "deploy dir: $DEPLOY"
echo "log dir: ${MIRROR_LOGDIR:-$HOME/mirror-logs}"
