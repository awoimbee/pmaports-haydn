#!/bin/sh
set -x
# Replace the hand-installed unit with the packaged one.
rm -f /usr/lib/systemd/system/qbootctl.service
apk add qbootctl-systemd 2>&1 | tail -4
set +x
echo
echo '=== packaged unit'
cat /usr/lib/systemd/system/qbootctl.service
echo
systemctl daemon-reload
systemctl enable qbootctl.service 2>&1 | tail -2
systemctl restart qbootctl.service
sleep 1
systemctl status qbootctl.service --no-pager 2>&1 | head -8
echo
qbootctl
