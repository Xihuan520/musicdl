#!/usr/bin/env bash
# 开机/容器重启后自检：cron 托管、crontab 条目、gh 授权、磁盘余量、上次运行结果
set -u
LOG="$HOME/mirror-logs/boot-$(date -u +%Y%m%dT%H%M%SZ).log"
mkdir -p "$HOME/mirror-logs"
{
  echo "== boot-check $(date -u +%FT%TZ) =="
  pgrep -a cron | head -2 || echo "[WARN] cron 未运行"
  if ! crontab -l 2>/dev/null | grep -q "musicdl-mirror-auto"; then
    echo "[FIX] crontab 缺少镜像任务，重新安装"
    bash "$HOME/mirror-automation/install-cron.sh" >>"$LOG" 2>&1 || true
  fi
  crontab -l 2>/dev/null | sed 's/^/  cron| /'
  gh auth status 2>&1 | sed 's/^/  gh| /' | head -5
  for r in Xihuan520/musicdl Xihuan520/music-dl; do
    echo "  repo| $r $(gh api "repos/$r" --jq '.full_name+" stars="+(.stargazers_count|tostring)+" pushed="+.pushed_at' 2>&1 | head -1)"
  done
  df -h /home/user | tail -1 | sed 's/^/  disk| /'
  [ -f "$HOME/mirror-logs/last-run.json" ] && echo "  lastrun| $(cat "$HOME/mirror-logs/last-run.json")"
} >>"$LOG" 2>&1
