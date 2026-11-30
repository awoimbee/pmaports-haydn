#!/bin/sh
D=/lib/firmware/ath11k/WCN6855/hw2.1
mkdir -p $D
echo '=== install the fully upstream set'
cp -f /tmp/up-amss.bin  $D/amss.bin
cp -f /tmp/up-m3.bin    $D/m3.bin
cp -f /tmp/up-regdb.bin $D/regdb.bin
cp -f /tmp/up-board.bin $D/board.bin
chmod 644 $D/*
# force the board.bin fallback so we do not hit the vendor BDF entry
rm -f $D/board-2.bin
ls -l $D

echo
echo '=== rebind'
echo 0000:01:00.0 > /sys/bus/pci/drivers/ath11k_pci/unbind 2>&1 || true
sleep 1
echo 0000:01:00.0 > /sys/bus/pci/drivers/ath11k_pci/bind 2>&1 || echo 'bind failed'
sleep 8

echo
echo '=== dmesg'
dmesg | grep -iE 'ath11k|mhi|qmi|wmi|board' | tail -18
echo
echo '=== devices'
ls /sys/class/ieee80211/ 2>&1
ls /sys/class/net/ 2>&1
