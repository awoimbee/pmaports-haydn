#!/bin/sh
echo '=== sda15 first strings'
dd if=/dev/sda15 bs=4096 2>/dev/null | strings -n 8 | head -20
echo '=== rmmod old'
rmmod mtdoops 2>/dev/null; rmmod block2mtd 2>/dev/null
losetup -d /dev/loop0 2>/dev/null
echo '=== loop sda15 8M'
losetup -o 0 --sizelimit 8388608 /dev/loop0 /dev/sda15 2>&1
losetup -a 2>&1 | grep loop0
modprobe block2mtd block2mtd=/dev/loop0,2097152 2>&1
sleep 1
cat /proc/mtd
modprobe mtdoops mtddev=0 record_size=2097152 2>&1
sleep 1
dmesg | tail -5
