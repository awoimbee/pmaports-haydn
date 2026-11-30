#!/bin/bash
cd ~/code/haydn-pmos || exit 1
for p in dtbo_a vendor_boot_a boot_a; do
  echo -n "$p "
  zstd -dc "dump/partitions/$p.img.zst" | sha256sum
done
