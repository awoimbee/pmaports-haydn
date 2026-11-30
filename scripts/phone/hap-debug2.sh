#!/bin/sh
D=/sys/kernel/debug/regmap/0-03/registers
echo '=== current haptic regs'
grep -E '^f126:|^f046:|^f04c:' $D
echo '=== stop by reloading module'
modprobe -r pm8350b_haptics 2>&1
sleep 0.5
modprobe pm8350b_haptics 2>&1
sleep 0.5
grep -E '^f126:|^f046:|^f04c:' $D
echo '=== dmesg haptics'
dmesg | grep -iE 'haptic|8350b' | tail -10
echo '=== workload threads'
ps ax | grep -E 'kworker' | head -3
