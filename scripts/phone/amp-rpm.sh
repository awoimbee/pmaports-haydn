#!/bin/sh
echo on > /sys/bus/i2c/devices/1-0040/power/control
echo on > /sys/bus/i2c/devices/1-0041/power/control
amixer -c 0 cset "name='TERT_MI2S_RX Audio Mixer MultiMedia1'" 1 >/dev/null 2>&1
aplay -D hw:0,0 -q /tmp/t3.wav >/dev/null 2>&1 &
sleep 0.4
echo '=== 0.4s'
grep -iE '0002014:|0010010:|0014000:' /sys/kernel/debug/regmap/1-0041/registers | head -3
sleep 1
echo '=== 1.4s'
grep -iE '0002014:|0010010:|0014000:' /sys/kernel/debug/regmap/1-0041/registers | head -3
sleep 1
echo '=== 2.4s'
grep -iE '0002014:|0010010:|0014000:' /sys/kernel/debug/regmap/1-0041/registers | head -3
wait
amixer -c 0 cset "name='TERT_MI2S_RX Audio Mixer MultiMedia1'" 0 >/dev/null 2>&1
echo auto > /sys/bus/i2c/devices/1-0040/power/control
echo auto > /sys/bus/i2c/devices/1-0041/power/control
echo '=== dmesg'
dmesg | grep -iE 'cs35l41|asoc' | tail -6
