#!/usr/bin/env bash
# 幂等安装：1) 用户 crontab 条目  2) supervisord 托管 cron 守护进程（VM 重启后仍在）
set -eu
MARK="# musicdl-mirror-auto"
BOOT_MARK="# musicdl-mirror-boot"
AUTO="$HOME/mirror-automation/auto-sync.sh"
LOCK="$HOME/mirror-automation/.cron.lock"
SUPCONF=/runtime/vm_supervisor/services/musicdl-mirror-cron.conf

# 1) crontab
tmp=$(mktemp); crontab -l 2>/dev/null | grep -v "musicdl-mirror-auto\|musicdl-mirror-boot\|mirror-selftest" > "$tmp" || true
echo "17 3 * * * /usr/bin/flock -n $LOCK bash $AUTO >/dev/null 2>&1 $MARK" >> "$tmp"
echo "@reboot sleep 60 && bash $HOME/mirror-automation/boot-check.sh >/dev/null 2>&1 $BOOT_MARK" >> "$tmp"
crontab "$tmp"; rm -f "$tmp"
echo "[OK] crontab installed"

# 2) supervisord 托管 cron（无 systemd 环境下的持久化方案）
if [ -d /runtime/vm_supervisor/services ]; then
  sudo tee "$SUPCONF" >/dev/null <<'CONF'
[program:musicdl-mirror-cron]
command=/usr/sbin/cron -f
user=root
autorestart=true
startsecs=2
startretries=10
stdout_logfile=/home/user/mirror-logs/cron.stdout.log
stdout_logfile_maxbytes=5MB
stdout_logfile_backups=2
stderr_logfile=/home/user/mirror-logs/cron.stderr.log
stderr_logfile_maxbytes=5MB
stderr_logfile_backups=2
priority=40
CONF
  sudo supervisorctl -c /etc/mcp-vm/supervisord.conf reread >/dev/null 2>&1 || true
  sudo supervisorctl -c /etc/mcp-vm/supervisord.conf update >/dev/null 2>&1 || true
  sudo supervisorctl -c /etc/mcp-vm/supervisord.conf start musicdl-mirror-cron >/dev/null 2>&1 || true
  echo "[OK] cron 已由 supervisord 托管：$(sudo supervisorctl -c /etc/mcp-vm/supervisord.conf status musicdl-mirror-cron 2>&1)"
fi
pgrep -a cron | head -2 || echo "[WARN] cron 仍未运行"
