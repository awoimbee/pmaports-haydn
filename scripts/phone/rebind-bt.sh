#!/bin/sh
echo '=== serdev drivers'
ls /sys/bus/serial/drivers/ 2>&1
echo '=== serdev devices'
ls /sys/bus/serial/devices/ 2>&1
echo '=== current pwrseq/gpio'
grep -E 'gpio6[45] ' /sys/kernel/debug/gpio
cat /sys/kernel/debug/pwrseq | tail -6
echo
echo '=== unbind / rebind the BT serdev'
d=890000.serial:0.0
echo $d > /sys/bus/serial/drivers/hci_serdev/unbind 2>&1 || echo 'unbind failed'
sleep 1
echo $d > /sys/bus/serial/drivers/hci_serdev/bind 2>&1 || echo 'bind failed'
sleep 4
echo
echo '=== after rebind: pwrseq + gpio + dmesg'
cat /sys/kernel/debug/pwrseq | tail -10
grep -E 'gpio6[45] ' /sys/kernel/debug/gpio
dmesg | tail -12
