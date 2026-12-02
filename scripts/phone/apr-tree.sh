#!/bin/sh
echo '=== buses'
ls /sys/bus | grep -iE 'apr|gpr'
echo '=== apr devices via devices tree'
find /sys/devices -maxdepth 5 -name 'aprsvc*' 2>/dev/null | head
find /sys/devices -maxdepth 6 -name '*service@*' 2>/dev/null | head
echo '=== drivers'
ls /sys/bus/apr/drivers 2>&1 | head
echo '=== dais'
ls /sys/kernel/debug/asoc/dais 2>&1 | head
echo '=== asoc card'
ls "/sys/kernel/debug/asoc/Xiaomi Mi 11i" 2>&1 | head
echo '=== try open with asoc debug'
dmesg -C
aplay -D hw:0,0 /tmp/t.wav 2>&1 | tail -1
dmesg | tail -6
