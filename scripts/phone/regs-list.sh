#!/bin/sh
echo '=== regulators by name/state'
for d in /sys/class/regulator/regulator.*; do
  n=$(cat $d/name 2>/dev/null)
  s=$(cat $d/state 2>/dev/null)
  u=$(cat $d/microvolts 2>/dev/null)
  m=$(cat $d/min_microvolts 2>/dev/null)
  M=$(cat $d/max_microvolts 2>/dev/null)
  echo "$(basename $d) $n state=$s uV=$u min=$m max=$M"
done | sort -k2
echo
echo '=== regulator dmesg'
dmesg | grep -iE 'regulator' | tail -20
