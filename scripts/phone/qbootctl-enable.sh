#!/bin/sh
set -e
echo '=== install + enable the unit'
install -Dm644 /tmp/qbootctl.service /usr/lib/systemd/system/qbootctl.service
systemctl daemon-reload
systemctl enable qbootctl.service 2>&1 | tail -2
systemctl start qbootctl.service
sleep 1
systemctl is-enabled qbootctl.service
systemctl status qbootctl.service --no-pager 2>&1 | tail -8
echo
echo '=== slot state now'
qbootctl
