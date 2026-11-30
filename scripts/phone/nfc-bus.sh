#!/bin/sh
mount | grep -q 'debugfs on /sys/kernel/debug' || mount -t debugfs none /sys/kernel/debug
echo '=== i2c-0 (nfc) pinmux gpio60/61'
grep -E 'pin (60|61) ' /sys/kernel/debug/pinctrl/f100000.pinctrl/pinmux-pins
echo
echo '=== gpio levels 60/61/62/63/86/87'
grep -E 'gpio(60|61|62|63|86|87) ' /sys/kernel/debug/gpio
echo
echo '=== i2cdetect bus 1 (amps, known good)'
i2cdetect -y 1 2>&1
echo
echo '=== i2cdetect bus 0 (nfc)'
i2cdetect -y 0 2>&1
echo
echo '=== i2c-0 adapter info'
cat /sys/bus/i2c/devices/i2c-0/name /sys/bus/i2c/devices/i2c-0/uevent 2>/dev/null
echo
echo '=== nfc driver bound'
ls -l /sys/bus/i2c/devices/0-0028/driver 2>&1
