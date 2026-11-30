#!/bin/sh
echo '=== devmem available?'
command -v devmem || busybox devmem 2>&1 | head -2
echo
echo '=== try reading PARF_PHY_REFCLK (0x1c0004c) via /dev/mem'
busybox devmem 0x1c0004c 32 2>&1 || echo 'devmem failed'
echo
echo '=== compare: a known register (PARF_LTSSM 0x1c001b0)'
busybox devmem 0x1c001b0 32 2>&1 || echo 'devmem failed'
echo
echo '=== /dev/mem perms'
ls -l /dev/mem 2>&1
