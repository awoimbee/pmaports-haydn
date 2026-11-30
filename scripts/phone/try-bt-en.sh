#!/bin/sh
# Runtime (no DT, no voltage change) test of the WCN6855 shared-PMU hypothesis:
# BT_EN (TLMM gpio 65) is currently left low by the driver, so the combo chip's
# PMU may never fully start.  Drive it high from userspace and ask PCIe to
# rescan.
echo '=== gpiochip bases'
for c in /sys/class/gpio/gpiochip*; do
  echo "$(basename $c): label=$(cat $c/label) base=$(cat $c/base) ngpio=$(cat $c/ngpio)"
done
echo
base=$(for c in /sys/class/gpio/gpiochip*; do
         if [ "$(cat $c/label)" = "f100000.pinctrl" ]; then cat $c/base; fi
       done)
echo "TLMM base = $base -> BT_EN = $((base + 65)), WLAN_EN = $((base + 64))"
bt=$((base + 65))
echo
echo "=== export gpio $bt (BT_EN)"
echo $bt > /sys/class/gpio/export 2>&1 || echo 'export failed (already claimed?)'
echo out > /sys/class/gpio/gpio$bt/direction 2>&1
echo 1 > /sys/class/gpio/gpio$bt/value 2>&1
cat /sys/class/gpio/gpio$bt/direction /sys/class/gpio/gpio$bt/value 2>&1
echo
echo '=== gpio state now'
grep -E 'gpio6[45] ' /sys/kernel/debug/gpio
sleep 2
echo
echo '=== PCIe rescan'
echo 1 > /sys/bus/pci/rescan
sleep 3
ls /sys/bus/pci/devices/
dmesg | tail -6
