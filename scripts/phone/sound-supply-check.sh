#!/bin/sh
echo '=== uptime'; uptime
echo '=== cs35l41 errors'
dmesg | grep -i -E 'cs35l41|Enable|PUP|supply' | tail -15
echo '=== amp runtime'
for d in 1-0040 1-0041; do echo "$d: $(cat /sys/bus/i2c/devices/$d/power/runtime_status 2>/dev/null)"; done
echo '=== supply rails'
for r in pm8350c_l6 pm8350c_l7; do
  for d in /sys/class/regulator/regulator.*; do
    [ "$(cat $d/name 2>/dev/null)" = "$r" ] && echo "$r state=$(cat $d/state) uV=$(cat $d/microvolts) open=$(cat $d/num_users 2>/dev/null)"
  done
done
