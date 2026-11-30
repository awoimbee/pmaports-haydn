#!/bin/sh
d=/sys/class/leds/white:flash-0
echo 255 > "$d/brightness"
echo "torch: $(cat "$d/brightness")"
sleep 25
echo 0 > "$d/brightness"
echo "torch: $(cat "$d/brightness")"
