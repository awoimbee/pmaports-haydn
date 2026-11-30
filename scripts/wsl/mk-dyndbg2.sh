#!/bin/bash
set -e
cd /mnt/c/Users/Arthur
CMD='clk_ignore_unused pd_ignore_unused fw_devlink=permissive pmos.debug-shell panic=5 console=tty0 loglevel=8 ignore_loglevel initcall_debug dyndbg="file drivers/base/dd.c +p; file drivers/pinctrl/core.c +p; file drivers/pinctrl/pinmux.c +p; file drivers/gpio/gpiolib.c +p; file drivers/pinctrl/qcom/pinctrl-msm.c +p" console=ttyMSM0,115200n8 earlycon=qcom_geni,0x98c000'
python3 /home/arthur/patch-vendor-cmdline.py \
	haydn-vendor_boot-v3-dyndbg.img \
	haydn-vendor_boot-v3-dyndbg2.img \
	"$CMD"
ls -l haydn-vendor_boot-v3-dyndbg2.img
