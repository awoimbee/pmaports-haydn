#!/bin/sh
echo '=== spmi-sdam module'
lsmod | grep -i sdam
ls /sys/bus/nvmem/devices/ 2>&1
echo
echo '=== haptics device'
D=$(ls -d /sys/bus/platform/devices/*haptics* 2>/dev/null | head -1)
echo "dev: $D"
[ -n "$D" ] && { ls -l $D/driver 2>&1; cat $D/uevent 2>&1; }
echo
echo '=== pm8350b device driver'
ls -l /sys/bus/spmi/devices/*/driver 2>/dev/null | head
echo
echo '=== try bind/retry'
modprobe -r pm8350b_haptics 2>&1
modprobe pm8350b_haptics 2>&1
sleep 1
dmesg | tail -8
echo
echo '=== nfc irq after a minute'
grep -iE 'nfc|nxp' /proc/interrupts
ls -l /sys/bus/i2c/devices/0-0028/driver 2>&1
echo
echo '=== pin14 mux'
grep -E 'pin 14 ' /sys/kernel/debug/pinctrl/33c0000.pinctrl/pinmux-pins 2>&1
grep -E 'gpio14 ' /sys/kernel/debug/gpio 2>&1 | head -3
