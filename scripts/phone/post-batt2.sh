#!/bin/sh
echo '=== restore hexagonrpcd 0.4.0'
apk add hexagonrpcd hexagonrpcd-systemd hexagonrpcd-udev 2>&1 | tail -4
apk info -e hexagonrpcd 2>&1
echo '=== battmgr'
time cat /sys/class/power_supply/qcom-battmgr-bat/time_to_full_avg 2>&1
echo '=== dmesg battmgr warnings'
dmesg | grep -iE 'battmgr|time_to_full' | tail -8
echo 'count -110:'; dmesg | grep -c 'time_to_full_avg'
echo '=== haptics'
grep -c 'pm8350b-haptics' /proc/bus/input/devices
