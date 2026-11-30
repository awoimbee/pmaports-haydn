#!/bin/sh
pkill -f neard 2>/dev/null
/usr/libexec/nfc/neard -d 2>/dev/null
sleep 1
echo '=== initial state'
nfctool -l 2>&1 | grep -E 'nfc0|Powered'
echo
echo '=== disable then enable (clears hard_fault)'
nfctool -d nfc0 -0 2>&1 | head -2
sleep 0.3
nfctool -d nfc0 -1 2>&1 | head -2
sleep 0.5
nfctool -l 2>&1 | grep -E 'nfc0|Powered'
echo
echo '=== dmesg'
dmesg | tail -8
echo
echo '=== irq count'
grep -i nxp /proc/interrupts
echo
echo '=== gpio 87 / 63'
grep -E 'gpio(63|87) ' /sys/kernel/debug/gpio 2>/dev/null
