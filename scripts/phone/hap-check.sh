#!/bin/sh
echo '=== uptime'; uptime
echo '=== module/device'
lsmod | grep -i pm8350b
dmesg | grep -iE 'haptics|8350b' | tail -6
D=$(ls -d /sys/bus/platform/devices/*haptics* 2>/dev/null | head -1)
echo "dev=$D driver=$(readlink -f $D/driver 2>/dev/null)"
echo
echo '=== input devices'
grep -i -B2 -A6 'pm8350b-haptics' /proc/bus/input/devices 2>/dev/null
echo
echo '=== haptics regs at rest'
grep -E '^f04[0-9a-f]:|^f05[0-9a-f]:|^f06[0-9a-f]:' /sys/kernel/debug/regmap/0-03/registers 2>/dev/null
