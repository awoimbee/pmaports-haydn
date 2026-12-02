#!/bin/sh
REL=7.3.0
ls /lib/modules/$REL/kernel/drivers/mtd/devices/block2mtd.ko* 2>&1
modprobe block2mtd block2mtd=/dev/sda15,2097152 2>&1
sleep 1
echo '=== /proc/mtd'; cat /proc/mtd
ls -l /dev/mtd* 2>&1
modprobe mtdoops mtddev=0 2>&1
echo '=== dmesg'; dmesg | tail -8
