#!/bin/sh
rmmod mtdoops 2>/dev/null
rmmod block2mtd 2>/dev/null
modprobe block2mtd block2mtd=/dev/sda13,2097152 2>&1
sleep 1
cat /proc/mtd
modprobe mtdoops mtddev=0 record_size=2097152 2>&1
sleep 1
lsmod | grep -E 'mtdoops|block2mtd'
echo '=== marker test'
echo 'mtdoops-marker-12345' > /dev/kmsg
sleep 1
dd if=/dev/mtd0 bs=4096 2>/dev/null | strings | grep -a 'mtdoops-marker-12345' | tail -2
echo '=== dmesg'; dmesg | tail -4
