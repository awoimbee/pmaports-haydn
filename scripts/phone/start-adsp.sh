#!/bin/sh
echo start > /sys/class/remoteproc/remoteproc0/state
sleep 8
echo "state: $(cat /sys/class/remoteproc/remoteproc0/state)"
echo '--- dmesg'
dmesg | grep -i -E 'adsp|q6v5|glink|pmic_glink|battmgr|ucsi|charger' | tail -30
echo '--- power supply'
ls /sys/class/power_supply/
cat /sys/class/power_supply/*/uevent 2>/dev/null | head -30
echo '--- typec'
ls /sys/class/typec 2>&1
echo '--- aux'
cat /sys/bus/auxiliary/devices/*/driver/../uevent 2>/dev/null | head
for a in /sys/bus/auxiliary/devices/*; do echo "$a -> $(readlink -f $a/driver 2>/dev/null | xargs -r basename)"; done
