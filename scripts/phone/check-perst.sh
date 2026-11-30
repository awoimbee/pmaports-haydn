#!/bin/sh
echo '=== PERST / CLKREQ / WAKE pins'
grep -nE 'gpio9[0-9]' /sys/kernel/debug/gpio | sed -n '1,12p'
echo
echo '=== all claimed TLMM gpios (labelled ones)'
awk '/f100000.pinctrl/{f=1} f' /sys/kernel/debug/gpio | grep -vE '^\s+gpio[0-9]+ *: (in|out)' | head -30
echo
echo '=== internal PMU LDOs'
grep -E 'vreg_pmu' /sys/kernel/debug/regulator/regulator_summary | head -20
echo
echo '=== who consumes vddpcie1p8 (grep DT)'
echo '(checked in source tree)'
