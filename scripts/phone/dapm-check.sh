#!/bin/sh
echo '=== dmesg dapm errors'
dmesg | grep -iE 'no dapm match|dapm|route' | head -20
echo
echo '=== dapm dir'
ls '/sys/kernel/debug/asoc/Xiaomi Mi 11i/dapm' 2>&1
echo
echo '=== widgets containing MIC BIAS'
grep -ril 'MIC BIAS' '/sys/kernel/debug/asoc/Xiaomi Mi 11i/dapm' 2>/dev/null | head
find '/sys/kernel/debug/asoc/Xiaomi Mi 11i/dapm' -maxdepth 2 -iname '*BIAS*' 2>/dev/null | head
