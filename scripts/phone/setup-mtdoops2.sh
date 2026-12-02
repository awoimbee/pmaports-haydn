#!/bin/sh
rmmod mtdoops 2>&1
modprobe mtdoops mtddev=0 record_size=4194304 2>&1
sleep 1
lsmod | grep mtdoops
dmesg | tail -4
echo '=== test console write'
echo 'mtdoops-test-marker' > /dev/kmsg
sync
sleep 1
dd if=/dev/mtd0 bs=4096 2>/dev/null | strings | grep -a 'mtdoops-test-marker' | tail -2
