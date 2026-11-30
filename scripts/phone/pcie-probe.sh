#!/bin/sh
d=/sys/kernel/debug/1c00000.pcie

echo '=== diagnostic node'
ls -l $d 2>&1

echo
echo '=== state before'
cat $d/state 2>&1

echo
echo '=== dmesg at probe time'
dmesg | grep -E 'diag:|qcom-pcie' | head -10

echo
echo '=== trigger re-run of power-on + link training'
echo 1 > $d/retrain 2>&1 || echo 'retrain write failed'

echo
echo '=== state after'
cat $d/state 2>&1

echo
echo '=== rescan the bus'
echo 1 > /sys/bus/pci/rescan 2>&1
sleep 2
ls /sys/bus/pci/devices/

echo
echo '=== dmesg tail'
dmesg | grep -E 'diag:|pcie|ath11k' | tail -14
