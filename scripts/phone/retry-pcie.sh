#!/bin/sh
echo '=== PCIe host driver name'
ls /sys/bus/platform/drivers/ | grep -i pcie
drv=$(ls /sys/bus/platform/drivers/ | grep -x 'qcom-pcie\|pcie-qcom' | head -1)
echo "driver: $drv"
dev=1c00000.pcie
echo
echo '=== try pci rescan first'
echo 1 > /sys/bus/pci/rescan
sleep 2
ls /sys/bus/pci/devices/
echo
echo '=== unbind/bind the PCIe host to re-run link training'
echo $dev > /sys/bus/platform/drivers/$drv/unbind 2>&1 || echo 'unbind failed'
sleep 1
echo $dev > /sys/bus/platform/drivers/$drv/bind 2>&1 || echo 'bind failed'
sleep 6
echo
echo '=== result'
ls /sys/bus/pci/devices/
dmesg | grep -i -E 'pcie|ath11k' | tail -12
