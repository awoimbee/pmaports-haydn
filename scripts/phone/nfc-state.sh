#!/bin/sh
echo '=== nfc class'
ls -l /sys/class/nfc/ 2>&1
for f in /sys/class/nfc/*/name /sys/class/nfc/*/device/* ; do :; done
echo
echo '=== nfc device driver + power'
readlink -f /sys/bus/i2c/devices/0-0028/driver 2>&1
cat /sys/bus/i2c/devices/0-0028/power/runtime_status 2>&1
echo
echo '=== rfkill'
rfkill list 2>&1
echo
echo '=== neard + libnfc availability (installed)'
apk info 2>/dev/null | grep -iE 'neard|nfc|libnfc' || echo '  none installed'
echo
echo '=== apk search'
apk search -x neard 2>&1 | head
apk search nfc 2>&1 | head -20
echo
echo '=== gpio state'
grep -E 'gpio(62|86|87) ' /sys/kernel/debug/gpio 2>&1
echo
echo '=== dmesg nfc'
dmesg | grep -iE 'nfc|nxp' | tail -15
