#!/bin/sh
echo '=== boot/uptime'; uptime
echo '=== sound card'; cat /proc/asound/cards
echo
echo '=== start neard'
pkill -f neard 2>/dev/null
/usr/libexec/nfc/neard -d 2>&1 | tail -2
sleep 2
pgrep -a neard
echo
echo '=== enable'
nfctool -d nfc0 -1 2>&1 | head -3
sleep 1
echo
echo '=== do a CORE_RESET through the driver by enabling; check irq'
grep -iE 'nxp' /proc/interrupts
echo
echo '=== poll 8s'
timeout 10 nfctool -d nfc0 -p 2>&1 | head -8
echo
echo '=== dmesg'
dmesg | grep -iE 'nfc|nxp|nci' | tail -8
echo
echo '=== micbias regs after nfc (sanity)'
grep -E '^3025:' /sys/kernel/debug/regmap/sdw:3:0:0217:010d:00:3-wcd938x_csr/registers 2>/dev/null
