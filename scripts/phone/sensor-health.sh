#!/bin/sh
echo '=== state'
cat /sys/class/remoteproc/remoteproc2/state 2>&1
systemctl is-active hexagonrpcd-sdsp
echo '=== dmesg sensor'
dmesg | grep -iE 'sensor_process|sns_registry|crash detected|remoteproc2' | tail -10
echo '=== ssc retry'
timeout 12 ssccli --sensor accelerometer --timeout 8 2>&1 | tail -4
echo '=== log'
journalctl -u hexagonrpcd-sdsp -b --no-pager -o cat 2>/dev/null | tail -8
