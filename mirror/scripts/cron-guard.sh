#!/usr/bin/env bash
# cron 守护循环：确保系统 cron 始终在跑（兼容平台自带的 cron，不抢 pidfile）
while :; do
  if ! pgrep -x cron >/dev/null 2>&1; then
    ( /usr/sbin/cron -f >>"$HOME/mirror-logs/cron-guard.log" 2>&1 & ) || true
    sleep 5
    pgrep -x cron >/dev/null 2>&1 || ( service cron start >/dev/null 2>&1 || true )
  fi
  sleep 30
done
