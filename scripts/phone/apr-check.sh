#!/bin/sh
echo '=== apr bus'
ls -l /sys/bus/apr/devices/ 2>&1
for d in /sys/bus/apr/devices/*; do [ -e "$d" ] && echo "$d -> $(readlink -f $d/driver 2>/dev/null)"; done
echo '=== apr service dirs'
ls /sys/bus/apr/devices/ 2>/dev/null | head
echo '=== q6 modules'
lsmod 2>/dev/null | grep -iE 'q6|snd|apr' | head
echo '=== glink'
ls /sys/bus/glink/devices 2>/dev/null | head
echo '=== dmesg apr/glink'
dmesg | grep -iE 'apr|glink|q6' | tail -10
