#!/bin/sh
D=/lib/firmware/ath11k/WCN6855/hw2.1
echo '=== restore vendor amss.bin'
[ -e $D/amss.bin.vendor ] && cp -f $D/amss.bin.vendor $D/amss.bin
ls -l $D/amss.bin
echo
echo '=== ath11k module parameters'
ls /sys/module/ath11k/parameters/ 2>&1
for p in /sys/module/ath11k/parameters/*; do
  [ -e "$p" ] || continue
  printf '%s = ' "$(basename $p)"; cat "$p" 2>/dev/null
done
echo
echo '=== enable debug'
echo 0xffffffff > /sys/module/ath11k/parameters/debug_mask 2>&1 || echo 'no debug_mask'
cat /sys/module/ath11k/parameters/debug_mask 2>/dev/null
echo
echo '=== rebind'
echo 0000:01:00.0 > /sys/bus/pci/drivers/ath11k_pci/unbind 2>&1 || true
sleep 1
echo 0000:01:00.0 > /sys/bus/pci/drivers/ath11k_pci/bind 2>&1 || echo 'bind failed'
sleep 8
echo
echo '=== last ath11k lines'
dmesg | grep -iE 'ath11k|mhi|qmi|wmi' | tail -40
