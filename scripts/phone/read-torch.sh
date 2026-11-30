#!/bin/sh
d=/sys/class/leds/white:flash-0
echo "brightness=$(cat $d/brightness) max=$(cat $d/max_brightness)"
