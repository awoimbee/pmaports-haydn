#!/bin/sh
echo '=== pci devices'
ls /sys/bus/pci/devices/
for d in /sys/bus/pci/devices/*; do
  [ -e "$d/vendor" ] || continue
  printf '%s  %s:%s  class=%s  driver=%s\n' "$(basename $d)" \
    "$(cat $d/vendor)" "$(cat $d/device)" "$(cat $d/class)" \
    "$(basename $(readlink -f $d/driver 2>/dev/null) 2>/dev/null)"
done
echo
echo '=== ath11k / mhi / qrtr'
dmesg | grep -i -E 'ath11k|mhi|qrtr|wcn' | tail -20
ls /sys/class/ieee80211/ 2>&1
ls /sys/class/net/ 2>&1
echo
echo '=== firmware requests'
dmesg | grep -i 'firmware' | tail -8
