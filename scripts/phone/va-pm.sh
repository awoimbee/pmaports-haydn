#!/bin/sh
D=/sys/bus/platform/devices/3370000.codec
echo '=== runtime pm'
cat $D/power/runtime_status $D/power/control $D/power/runtime_suspended_time 2>&1
echo
echo '=== system sleep state'
cat /sys/power/state 2>&1
echo '=== screen / session'
cat /sys/class/backlight/*/brightness 2>&1
echo
echo '=== force runtime resume'
echo on > $D/power/control 2>&1
sleep 0.3
cat $D/power/runtime_status 2>&1
grep -A2 'current state' /sys/kernel/debug/pinctrl/pinctrl-handles | grep -B1 -A1 '3370000' | head -6
echo
echo '=== now try pinctrl state list'
grep -B2 -A12 'device: 3370000.codec' /sys/kernel/debug/pinctrl/pinctrl-handles | head -30
