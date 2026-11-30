#!/bin/sh
echo '=== wifi@0 binding'
d=/sys/bus/platform/devices/1c00000.pcie:pcie@0:wifi@0
ls -l $d/driver 2>&1
echo
echo '=== pwrseq debugfs'
ls /sys/kernel/debug/pwrseq 2>&1 | head
ls /sys/kernel/debug/ 2>&1 | head -20
echo
echo '=== pinctrl debugfs gpio state (64,65,153)'
for p in /sys/kernel/debug/pinctrl/*/gpio; do echo "-- $p"; head -1 $p; grep -E 'gpio(64|65|153) ' $p; done 2>/dev/null
echo
echo '=== try reading TLMM via devmem'
for a in 0xf140000 0xf140004 0xf144000 0xf144004 0xf19c000 0xf19c004; do
  printf '%s = ' $a
  devmem $a 2>/dev/null || echo 'n/a'
done
echo
echo '=== all regulator consumers of s11/s12/pm8350c_s1'
cat /sys/kernel/debug/regulator/regulator_summary 2>/dev/null | sed -n '1,60p'
