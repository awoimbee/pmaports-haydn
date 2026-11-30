#!/bin/sh
d=/sys/class/leds/white:flash-0
b=/sys/class/power_supply/qcom-battmgr-bat

samples() {
  echo "  status=$(cat $b/status) v=$(cat $b/voltage_now) i=$(cat $b/current_now) p=$(cat $b/power_now 2>/dev/null)"
}

echo '=== idle (LED off)'
for i in 1 2 3; do samples; sleep 1; done

echo
echo '=== torch at full brightness (5 s)'
echo 255 > "$d/brightness"
for i in 1 2 3 4 5; do samples; sleep 1; done

echo
echo '=== off again'
echo 0 > "$d/brightness"
for i in 1 2 3; do samples; sleep 1; done
