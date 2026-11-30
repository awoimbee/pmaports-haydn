#!/bin/bash
set -e
cd /mnt/c/Users/Arthur

DBG='dyndbg="file drivers/base/* +p; file drivers/gpio/* +p; file drivers/pinctrl/* +p; file drivers/irqchip/* +p; file kernel/irq/irqdomain.c +p; file drivers/soc/qcom/* +p"'

CMD="clk_ignore_unused pd_ignore_unused fw_devlink=permissive pmos.debug-shell panic=5 console=tty0 loglevel=8 ignore_loglevel initcall_debug rcupdate.rcu_cpu_stall_timeout=4 $DBG console=ttyMSM0,115200n8 earlycon=qcom_geni,0x98c000"

echo "cmdline length: ${#CMD}"
python3 /home/arthur/patch-vendor-cmdline.py \
	haydn-vendor_boot-v3-dyndbg2.img \
	haydn-vendor_boot-v3-maxdbg.img \
	"$CMD"
ls -l haydn-vendor_boot-v3-maxdbg.img
