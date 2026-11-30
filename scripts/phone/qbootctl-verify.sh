#!/bin/sh
echo '=== uptime / kernel'
uptime
uname -r
echo
echo '=== qbootctl.service at boot'
systemctl is-enabled qbootctl.service
systemctl status qbootctl.service --no-pager 2>&1 | head -12
echo
echo '=== qbootctl log lines from this boot'
journalctl -b -u qbootctl.service --no-pager 2>&1 | tail -6
echo
echo '=== slot state'
qbootctl
echo
echo '=== slot a successful?'
qbootctl -n a 2>&1
