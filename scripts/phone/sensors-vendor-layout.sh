#!/bin/sh
set -e
echo '=== extract vendor again'
rm -rf /tmp/vendorparts && mkdir -p /tmp/vendorparts
lpunpack -p vendor_a /dev/disk/by-partlabel/super /tmp/vendorparts 2>&1 | tail -2
mkdir -p /mnt/vendor
mount -t ext4 -o ro,loop /tmp/vendorparts/vendor_a.img /mnt/vendor
echo '=== oemconfig'
find /mnt/vendor -name 'oemconfig.so' 2>/dev/null
find /mnt/vendor -path '*sensors*' -maxdepth 5 2>/dev/null | head -20
echo '=== install /vendor layout for hexagonrpcd 0.3.2'
mkdir -p /vendor/etc
cp -a /mnt/vendor/etc/sensors /vendor/etc/ 2>&1
find /vendor/etc/sensors -maxdepth 2 | head
# oemconfig.so and other sensors.ssc files
if [ -d /mnt/vendor/lib64/sensors.ssc ]; then
  mkdir -p /vendor/lib64
  cp -a /mnt/vendor/lib64/sensors.ssc /vendor/lib64/ 2>&1
fi
find /mnt/vendor -name 'oemconfig.so' -exec cp -a {} /vendor/lib64/ \; 2>/dev/null || true
ls -l /vendor/lib64/oemconfig.so 2>&1
umount /mnt/vendor
rm -rf /tmp/vendorparts
