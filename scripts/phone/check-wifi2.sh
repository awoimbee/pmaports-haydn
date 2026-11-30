#!/bin/sh
echo '=== pci devices'
ls /sys/bus/pci/devices/
for d in /sys/bus/pci/devices/*; do
  [ -e "$d/vendor" ] || continue
  printf '%s  %s:%s  driver=%s\n' "$(basename $d)" "$(cat $d/vendor)" "$(cat $d/device)" \
    "$(basename $(readlink -f $d/driver 2>/dev/null) 2>/dev/null)"
done
echo
echo '=== ath11k / mhi / firmware'
dmesg | grep -i -E 'ath11k|mhi|amss|m3.bin|board-2|qmi|qrtr' | tail -30
echo
echo '=== net / ieee80211'
ls /sys/class/ieee80211/ 2>&1
ls /sys/class/net/ 2>&1
echo
echo '=== regulators now'
grep -E 'pm8350_s1[012]|pm8350c_s1 |pmr735a_s2 ' /sys/kernel/debug/regulator/regulator_summary
