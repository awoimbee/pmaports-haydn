#!/bin/sh
rd() {
  off=$1
  dd if=/dev/mem bs=4 skip=$((off / 4)) count=1 2>/dev/null | od -An -tx4
}
echo '=== reads via /dev/mem (arbitrary offsets, 32-bit)'
printf 'parf_phy_refclk (0x1c0004c): '; rd $((0x1c0004c))
printf 'parf_ltssm      (0x1c001b0): '; rd $((0x1c001b0))
printf 'parf_sys_ctrl   (0x1c00000): '; rd $((0x1c00000))
