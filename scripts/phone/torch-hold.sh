#!/bin/sh
# Hold the torch on for 18 s (used by the webcam check).
d=/sys/class/leds/white:flash-0
echo 255 > "$d/brightness"
sleep 18
echo 0 > "$d/brightness"
