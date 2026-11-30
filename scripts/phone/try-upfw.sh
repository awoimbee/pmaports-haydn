#!/bin/sh
D=/lib/firmware/ath11k/WCN6855/hw2.1
echo '=== current firmware identity'
md5sum $D/amss.bin $D/m3.bin 2>/dev/null
echo
echo '=== install upstream amss.bin (keep vendor board-2.bin + regdb)'
[ -e $D/amss.bin.vendor ] || cp -f $D/amss.bin $D/amss.bin.vendor
cp -f /tmp/amss-up.bin $D/amss.bin
chmod 644 $D/amss.bin
ls -l $D

echo
echo '=== rebind'
echo 0000:01:00.0 > /sys/bus/pci/drivers/ath11k_pci/unbind 2>&1 || true
sleep 1
echo 0000:01:00.0 > /sys/bus/pci/drivers/ath11k_pci/bind 2>&1 || echo 'bind failed'
sleep 7

echo
echo '=== dmesg'
dmesg | grep -E 'ath11k|mhi|qmi|wmi|board' | tail -20
echo
echo '=== devices'
ls /sys/class/ieee80211/ 2>&1
ls /sys/class/net/ 2>&1
