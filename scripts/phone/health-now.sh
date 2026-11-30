#!/bin/sh
echo '=== uptime/kernel'; uptime; uname -r
echo '=== boot/slot'
cat /proc/cmdline
echo '=== modules'
lsmod | grep -iE 'haptics|sdam|lpass'
echo '=== sound card'
cat /proc/asound/cards
echo '=== haptics input'
grep -i -A5 'pm8350b-haptics' /proc/bus/input/devices
echo '=== haptics regs idle'
grep -E '^f046:|^f048:|^f04c:' /sys/kernel/debug/regmap/0-03/registers 2>/dev/null
echo '=== nfc'
ls /sys/class/nfc/ 2>&1
grep -iE 'nxp' /proc/interrupts
echo '=== audio codec'
grep -iE 'cs35l41|wcd938|soundwire|swr' /proc/interrupts | head
echo '=== dmesg tail'
dmesg | tail -6
