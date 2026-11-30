#!/bin/sh
echo '=== install new board-2.bin (both hw2.0 and hw2.1)'
cp -f /tmp/board-2.bin /lib/firmware/ath11k/WCN6855/hw2.1/board-2.bin
cp -f /tmp/board-2.bin /lib/firmware/ath11k/WCN6855/hw2.0/board-2.bin
chmod 644 /lib/firmware/ath11k/WCN6855/hw2.1/board-2.bin
ls -l /lib/firmware/ath11k/WCN6855/hw2.1/

echo
echo '=== unbind / rebind the wifi device'
echo 0000:01:00.0 > /sys/bus/pci/drivers/ath11k_pci/unbind 2>&1 || echo 'unbind skipped'
sleep 1
echo 0000:01:00.0 > /sys/bus/pci/drivers/ath11k_pci/bind 2>&1 || echo 'bind failed'
sleep 6

echo
echo '=== dmesg'
dmesg | grep -E 'ath11k|mhi|qmi|board' | tail -22
echo
echo '=== wifi devices'
ls /sys/class/ieee80211/ 2>&1
ls /sys/class/net/ 2>&1
