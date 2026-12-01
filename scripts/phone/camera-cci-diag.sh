#!/bin/sh
echo '=== dmesg cci/camcc/clk errors'
dmesg | grep -iE 'cci|camcc|cam_cc|titan|deferred|i2c.*probe' | tail -30
echo '=== i2cdetect -l'
i2cdetect -l
echo '=== i2c names'
for f in /sys/bus/i2c/devices/i2c-*/name; do printf '%s: ' "$f"; cat "$f"; done
echo '=== platform devices'
ls /sys/bus/platform/devices/ | grep -iE 'cci|camcc|ac4|cam'
echo '=== cci driver'
ls /sys/bus/platform/drivers/ | grep -i cci
for d in /sys/bus/platform/drivers/*cci*; do echo "-- $d"; ls "$d" | head; done 2>/dev/null
echo '=== clock consumers of camcc'
cat /sys/kernel/debug/clk/clk_summary 2>/dev/null | grep -E 'cci@|cam_cc_cci' | head
echo '=== modules'
lsmod | grep -iE 'cci|camcc'
