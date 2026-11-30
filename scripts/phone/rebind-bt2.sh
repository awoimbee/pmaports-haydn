#!/bin/sh
d=serial0-0
drv=/sys/bus/serial/drivers/hci_uart_qca
echo "=== before"
grep -E 'gpio6[45] ' /sys/kernel/debug/gpio
echo "=== unbind"
echo $d > $drv/unbind 2>&1 || echo 'unbind failed'
sleep 1
echo "=== bind"
echo $d > $drv/bind 2>&1 || echo 'bind failed'
sleep 5
echo "=== after"
cat /sys/kernel/debug/pwrseq | grep -A3 'bluetooth-enable'
grep -E 'gpio6[45] ' /sys/kernel/debug/gpio
ls /sys/class/bluetooth/ 2>&1
dmesg | grep -i -E 'hci0|qca|bluetooth' | tail -8
