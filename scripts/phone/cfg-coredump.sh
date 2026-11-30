#!/bin/sh
C=/home/arthur/code/haydn-pmos/ports/linux-postmarketos-qcom-sm8350/config-postmarketos-qcom-sm8350.aarch64
echo '=== kernel config (coredump / debugfs)'
grep -E 'ATH11K|DEVCOREDUMP|PSTORE' "$C"
echo
echo '=== devcoredump class on device'
ls -l /sys/class/devcoredump/ 2>&1
echo
echo '=== restore vendor firmware set'
D=/lib/firmware/ath11k/WCN6855/hw2.1
[ -e $D/amss.bin.vendor ] && cp -f $D/amss.bin.vendor $D/amss.bin
cp -f /lib/firmware/ath11k/WCN6855/hw2.0/m3.bin $D/m3.bin 2>/dev/null
ls -l $D
