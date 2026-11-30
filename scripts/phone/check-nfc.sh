#!/bin/sh
echo '=== nfc class'
ls /sys/class/nfc/ 2>&1
for d in /sys/class/nfc/*; do
  [ -e "$d" ] || continue
  echo "--- $d"
  ls "$d" 2>/dev/null | head
  cat "$d/name" 2>/dev/null
done
echo
echo '=== nfc device nodes'
ls /dev/nfc* 2>&1
echo
echo '=== i2c client state'
d=/sys/bus/i2c/devices/0-0028
echo "driver: $(readlink -f $d/driver 2>/dev/null | xargs -r basename)"
echo
echo '=== enable / firmware gpio state'
grep -E 'gpio(62|86|87) ' /sys/kernel/debug/gpio
echo
echo '=== dmesg nfc'
dmesg | grep -i -E 'nfc|nxp' | tail -8
