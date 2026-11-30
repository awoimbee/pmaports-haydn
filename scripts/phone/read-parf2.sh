#!/bin/sh
echo '=== dd with errors visible'
dd if=/dev/mem bs=4 skip=$((0x1c0004c / 4)) count=1 2>&1 | od -An -tx4
echo
echo '=== dmesg for devmem/EPERM'
dmesg | tail -3
echo
echo '=== can we at least read a low page?'
dd if=/dev/mem bs=4 skip=0 count=1 2>&1 | od -An -tx4
