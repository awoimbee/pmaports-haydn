#!/bin/sh
echo '=== stop the haptics by reloading the module'
modprobe -r pm8350b_haptics 2>&1
sleep 0.5
modprobe pm8350b_haptics 2>&1
sleep 0.5
grep -E '^f046:|^f04c:' /sys/kernel/debug/regmap/0-03/registers 2>/dev/null
echo
echo '=== crash context'
dmesg | grep -n -B5 -A25 'el0t_64_sync_handler' | tail -45
