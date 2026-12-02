#!/bin/sh
busybox --list 2>/dev/null | grep -i devmem
echo '=== try dd read csiphy1 0xac6c800'
dd if=/dev/mem bs=4 count=1 skip=$((0xac6c800/4)) 2>&1 | od -An -tx4
echo '=== try devmem2?'
which devmem2 || echo no
