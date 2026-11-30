#!/bin/sh
echo '=== wifi@0 platform device'
d=/sys/bus/platform/devices/1c00000.pcie:pcie@0:wifi@0
ls -l $d/driver 2>&1
ls $d/ 2>&1 | head
echo
echo '=== pci-pwrctrl-pwrseq dmesg / all pcie'
dmesg | grep -i -E 'pwrctrl|pwrseq|pcie' | tail -25
echo
echo '=== wcn6855-pmu state'
ls /sys/bus/platform/devices/wcn6855-pmu/regulators/ 2>&1
echo
echo '=== BT: serial + uart18'
ls /sys/bus/serial-base/devices/ 2>&1
ls /sys/bus/serial/devices/ 2>&1
dmesg | grep -i -E 'geni|serial|ttyMSM|890000' | tail -15
echo
echo '=== i2c buses'
ls /sys/bus/i2c/devices/ 2>&1
for b in /sys/bus/i2c/devices/i2c-*; do echo "$b: $(cat $b/name)"; done 2>/dev/null
echo
echo '=== i2c15'
ls /sys/bus/platform/devices/ | grep -i '884000\|i2c' | head
echo
echo '=== modem / mpss'
dmesg | grep -i -E 'mpss|q6v5|remoteproc' | tail -20
cat /sys/class/remoteproc/remoteproc1/state 2>/dev/null
echo
echo '=== ipa node memory-region expectation'
ls /sys/bus/platform/devices/ | grep -i ipa
