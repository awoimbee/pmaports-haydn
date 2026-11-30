#!/bin/sh
apk add i2c-tools 2>&1 | tail -2
echo '=== i2c busses'
i2cdetect -l 2>&1
echo
echo '=== gpio 62/63/86/87 (idle, cold)'
mount | grep -q 'debugfs on /sys/kernel/debug' || mount -t debugfs none /sys/kernel/debug
grep -E 'gpio(62|63|86|87) ' /sys/kernel/debug/gpio 2>&1
echo
echo '=== enable nfc (nfctool -1)'
nfctool -d nfc0 -1 2>&1 | head -2
sleep 1
echo '=== gpio after enable'
grep -E 'gpio(62|63|86|87) ' /sys/kernel/debug/gpio 2>&1
echo
echo '=== i2cdetect on the nfc bus'
for b in 0 1 2 3 4 5 6 7; do
  if i2cdetect -y $b 2>/dev/null | grep -q ' 28 '; then echo "bus $b has 0x28"; i2cdetect -y $b 2>/dev/null; fi
done
echo
echo '=== interrupts'
grep -iE 'nxp|gpio87|nfc' /proc/interrupts | head
echo
echo '=== dmesg'
dmesg | grep -iE 'nfc|nxp|i2c' | tail -10
