#!/bin/sh
echo '=== uptime'; uptime
echo '=== battmgr property (timed)'
time cat /sys/class/power_supply/qcom-battmgr-bat/time_to_full_avg 2>&1
echo '=== dmesg battmgr (last 10)'
dmesg | grep -i battmgr | tail -10
echo '=== count of -110 reports since boot'
dmesg | grep -c 'time_to_full_avg'
echo '=== haptics device present'
grep -c 'pm8350b-haptics' /proc/bus/input/devices
