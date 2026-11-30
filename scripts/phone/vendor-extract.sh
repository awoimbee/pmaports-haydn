#!/bin/sh
set -e
echo '=== space'
df -h /tmp | tail -1
echo '=== extract vendor_a'
rm -rf /tmp/vendorparts && mkdir -p /tmp/vendorparts
lpunpack -p vendor_a /dev/disk/by-partlabel/super /tmp/vendorparts 2>&1 | tail -5
ls -l /tmp/vendorparts
echo '=== file type'
file /tmp/vendorparts/*.img 2>/dev/null || true
echo '=== mount'
rm -rf /mnt/vendor && mkdir -p /mnt/vendor
for t in ext4 erofs; do
  if mount -t $t -o ro,loop /tmp/vendorparts/vendor_a.img /mnt/vendor 2>/dev/null; then
    echo "mounted as $t"; break
  fi
done
ls /mnt/vendor 2>&1 | head
echo '=== rfsa sdsp'
find /mnt/vendor -path '*rfsa*' -maxdepth 5 2>/dev/null | head -20
find /mnt/vendor -path '*dsp*' -maxdepth 4 2>/dev/null | head -20
