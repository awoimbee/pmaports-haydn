#!/bin/bash
set -e
cd /mnt/c/Users/Arthur
CMD='clk_ignore_unused pd_ignore_unused fw_devlink=permissive pmos.debug-shell panic=5 console=tty0 loglevel=8 ignore_loglevel console=ttyMSM0,115200n8 earlycon=qcom_geni,0x98c000'
python3 /home/arthur/mk-vendor-full.py \
	haydn-vendor_boot-v3-nopinread.img \
	/tmp/initramfs-new \
	/home/arthur/dtb-build/haydn-full-qup.dtb \
	haydn-vendor_boot-v3-composite-qup.img \
	"$CMD"
ls -l haydn-vendor_boot-v3-composite-qup.img
