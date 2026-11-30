#!/bin/sh
d=/sys/class/leds/white:flash-0

echo '=== visible test: 3 torch blinks (0.5 s each), then one flash strobe'
for v in 64 160 255; do
  echo $v > "$d/brightness"
  sleep 0.5
  echo 0 > "$d/brightness"
  sleep 0.4
done
echo '  torch blinks done'

echo '=== flash strobe (1 A, 1.28 s)'
echo 1000000 > "$d/flash_brightness"
echo 1280000 > "$d/flash_timeout"
echo 1 > "$d/flash_strobe"
sleep 2
echo 0 > "$d/flash_strobe"
echo '  strobe done'

echo
echo '=== fault register after the test'
echo "flash_fault: $(cat "$d/flash_fault" 2>/dev/null)"
echo "brightness : $(cat "$d/brightness")"
