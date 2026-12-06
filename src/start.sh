#!/bin/bash
set -euo pipefail
# Bootstrap writes configuration, backups and state that can contain credentials.
umask 077

if [ -n "${TZ:-}" ] && [ -f "/usr/share/zoneinfo/${TZ}" ]; then
    ln -sf "/usr/share/zoneinfo/${TZ}" /etc/localtime
fi

if [ -x /sbin/syslogd ]; then
    /sbin/syslogd -n -O /dev/stdout &
elif command -v busybox >/dev/null 2>&1; then
    busybox syslogd -n -O /dev/stdout &
fi

# bootstrap.py validates WEEWX_UMASK and fails before this point if it is unsafe.
python /usr/local/lib/weewx-container/bootstrap.py
# weewxd creates the public website: a separate web server must be able to read it.
umask "${WEEWX_UMASK:-022}"
echo "[INFO] Launching WeeWX ${WEEWX_VERSION} (Forecast ${WEEWX_FORECAST_VERSION}) with umask $(umask)"
exec weewxd --config "${WEEWX_HOME}/weewx.conf"
