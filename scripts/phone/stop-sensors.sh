#!/bin/sh
echo '=== enabled hexagon units'
systemctl list-unit-files 'hexagonrpcd*' 2>/dev/null | head
echo '=== stop them'
systemctl disable --now hexagonrpcd-sdsp.service 2>&1 | tail -1
systemctl disable --now hexagonrpcd-adsp-sensorspd.service 2>&1 | tail -1
systemctl disable --now hexagonrpcd-adsp-rootpd.service 2>&1 | tail -1
systemctl disable --now hexagonrpcd-adsp.service 2>&1 | tail -1
systemctl disable --now hexagonrpcd.service 2>&1 | tail -1
sleep 2
echo '=== slpi state'
cat /sys/class/remoteproc/remoteproc*/state 2>/dev/null
dmesg | tail -5
