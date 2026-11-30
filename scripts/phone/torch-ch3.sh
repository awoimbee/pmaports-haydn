#!/bin/sh
echo 255 > /sys/class/leds/white:flash-3/brightness
sleep 9
echo 0 > /sys/class/leds/white:flash-3/brightness
