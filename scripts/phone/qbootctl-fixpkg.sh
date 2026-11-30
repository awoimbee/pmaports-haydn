#!/bin/sh
set -x
apk fix qbootctl-systemd 2>&1 | tail -3
set +x
ls -l /usr/lib/systemd/system/qbootctl.service
cat /usr/lib/systemd/system/qbootctl.service
systemctl daemon-reload
systemctl enable qbootctl.service 2>&1 | tail -2
systemctl restart qbootctl.service
sleep 1
systemctl status qbootctl.service --no-pager 2>&1 | head -10
echo
qbootctl
