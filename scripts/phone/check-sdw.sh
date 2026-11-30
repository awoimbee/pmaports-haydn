#!/bin/sh
echo '=== soundwire masters and slaves'
for m in /sys/bus/soundwire/devices/*; do
  echo "$m"
done
echo
echo '=== master driver binding'
for d in /sys/bus/soundwire/devices/*; do
  if [ -e "$d/driver" ]; then echo "$(basename $d) -> $(basename $(readlink $d/driver))"; fi
done
echo
echo '=== full soundwire dmesg (unfiltered)'
dmesg | grep -i -E 'sdw|soundwire' | head -40
echo
echo '=== macros'
for m in /sys/bus/platform/devices/*macro*; do
  [ -e "$m" ] || continue
  echo "$(basename $m) -> $(basename $(readlink -f $m/driver 2>/dev/null))"
done
echo
echo '=== clk tree for the macros'
ls /sys/kernel/debug/clk/ 2>/dev/null | grep -i -E 'lpass|mclk|fsgen' | head -10
