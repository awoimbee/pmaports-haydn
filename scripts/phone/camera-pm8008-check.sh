#!/bin/sh
echo '=== dmesg pm8008/imx355'
dmesg | grep -iE 'pm8008|imx355|regulator.*failed' | tail -15
echo '=== pm8008 regulators'
for r in /sys/class/regulator/*/name; do n=$(cat "$r" 2>/dev/null); case "$n" in *pm8008*) echo "$n";; esac; done
echo '=== i2ctransfer read 0x9 reg 0x4000 (LDO1 vs)'
i2ctransfer -y -f 2 w2@0x9 0x40 0x00 r2 2>&1
echo '=== i2ctransfer read 0x9 reg 0x4600 (LDO7 vs)'
i2ctransfer -y -f 2 w2@0x9 0x46 0x00 r2 2>&1
echo '=== imx355 bind state'
ls -l /sys/bus/i2c/drivers/imx355/ 2>&1
echo '=== media devices'
ls /dev/media* 2>&1
echo '=== video nodes'
for v in /sys/class/video4linux/video*; do printf '%s: ' "$v"; cat "$v/name" 2>/dev/null; done | head -20
