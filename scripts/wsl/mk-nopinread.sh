#!/bin/bash
set -e
cd /mnt/c/Users/Arthur
CMD='clk_ignore_unused pd_ignore_unused fw_devlink=permissive pmos.debug-shell panic=5 console=tty0 loglevel=8 ignore_loglevel dyndbg="file drivers/base/dd.c +p" console=ttyMSM0,115200n8 earlycon=qcom_geni,0x98c000'
python3 /home/arthur/mk-vendor-dtb.py \
	haydn-vendor_boot-v3-fullusb-earlycon.img \
	/home/arthur/dtb-build/haydn-full-noread.dtb \
	haydn-vendor_boot-v3-nopinread.img \
	"$CMD"
ls -l haydn-vendor_boot-v3-nopinread.img
