#!/bin/sh
echo '=== partitions with labels'
ls /dev/disk/by-partlabel/ 2>/dev/null | tr '\n' ' '
echo
echo
echo '=== sizes of vendor-related partitions'
for p in vendor_a vendor_dlkm_a system_a product_a super; do
  d=/dev/disk/by-partlabel/$p
  if [ -e "$d" ]; then
    printf '%-14s -> %-12s %s bytes\n' "$p" "$(readlink -f $d)" "$(blockdev --getsize64 $d 2>/dev/null)"
  else
    echo "$p: absent"
  fi
done
echo
echo '=== current mounts (make sure nothing of ours is there)'
mount | grep -E 'by-partlabel|/mnt' || echo '(none)'
