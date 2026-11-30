#!/bin/bash
set -eu
cd ~/code/haydn-pmos
FB=/mnt/c/Users/Arthur/tools/platform-tools/fastboot.exe
for p in dtbo_a vendor_boot_a; do
  zstd -dqf "dump/partitions/$p.img.zst" -o "/tmp/$p.img"
  echo "== flashing $p"
  "$FB" flash "$p" "$(wslpath -w "/tmp/$p.img")"
done
"$FB" --set-active=a
"$FB" reboot
echo "stock dtbo_a/vendor_boot_a restored; rebooting to Android"
