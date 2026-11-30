#!/bin/sh
SRC=/lib/firmware/ath11k/WCN6855/hw2.0
DST=/lib/firmware/ath11k/WCN6855/hw2.1

echo '=== create hw2.1 from hw2.0'
mkdir -p $DST
for f in amss.bin m3.bin board-2.bin regdb.bin; do
  cp -f $SRC/$f $DST/$f
done
ls -l $DST

echo
echo '=== driver dir'
ls /sys/bus/pci/drivers/ | grep -i ath11k

echo
echo '=== bind the device again'
echo 0000:01:00.0 > /sys/bus/pci/drivers/ath11k_pci/bind 2>&1 || echo 'bind failed'
sleep 4

echo
echo '=== dmesg'
dmesg | grep -E 'ath11k|mhi|qmi|firmware' | tail -25
echo
echo '=== devices'
ls /sys/class/ieee80211/ 2>&1
ls /sys/class/net/ 2>&1
