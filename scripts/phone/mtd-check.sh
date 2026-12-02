#!/bin/sh
echo '=== cmdline'; cat /proc/cmdline
echo '=== /proc/mtd'; cat /proc/mtd 2>&1
echo '=== block dev'; ls -l /dev/block/sda15 2>&1; ls -l /dev/sda15 2>&1
echo '=== mtd modules/builtin'; ls /lib/modules/7.3.0/kernel/drivers/mtd/ 2>&1 | head
grep -iE 'block2mtd|mtdblock|mtdoops' /lib/modules/7.3.0/modules.builtin 2>/dev/null | head
echo '=== dmesg mtd'; dmesg | grep -iE 'mtd|block2mtd|oops' | tail -20
