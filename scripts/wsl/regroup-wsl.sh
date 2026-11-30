#!/bin/bash
set -e
R=/mnt/c/Users/Arthur/Documents/haydn-pma
mkdir -p "$R/scripts/wsl" "$R/dts" "$R/initramfs" "$R/docs"

cd /home/arthur
for f in *.sh *.py; do
	[ -e "$f" ] || continue
	mv -f "$f" "$R/scripts/wsl/"
done

K=/home/arthur/code/linux-sm8250-7.2.0/arch/arm64/boot/dts/qcom
cp -f "$K/sm8350-xiaomi-haydn-full.dts" "$R/dts/"
cp -f "$K/sm8350-xiaomi-haydn.dts" "$R/dts/"
cp -f /home/arthur/dtb-build/haydn-full-final.dtb \
      /home/arthur/dtb-build/haydn-full-qup.dtb \
      /home/arthur/dtb-build/haydn-full-noread.dtb "$R/dts/"
cp -f /tmp/initramfs-new "$R/initramfs/initramfs-pmos-haydn.zst"
cp -f /home/arthur/code/haydn-pmos/NOTES.md "$R/docs/NOTES.md"

ls -1 "$R/scripts/wsl" | wc -l
ls -l "$R/dts"
