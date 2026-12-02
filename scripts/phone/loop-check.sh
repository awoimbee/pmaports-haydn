#!/bin/sh
which losetup
ls -l /dev/loop-control /dev/loop0 2>&1
echo '=== partition sizes'
cat /proc/partitions | grep -E 'sda13|sda15'
echo '=== unload mtdoops/block2mtd'
rmmod mtdoops 2>&1
rmmod block2mtd 2>&1
lsmod | grep -E 'mtdoops|block2mtd'
