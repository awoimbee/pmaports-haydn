#!/bin/sh
dmesg -C
amixer -c 0 cset "name='TERT_MI2S_RX Audio Mixer MultiMedia1'" 1 >/dev/null 2>&1
aplay -D hw:0,0 -q /tmp/t3.wav >/dev/null 2>&1 &
APID=$!
sleep 0.5
echo '=== at 0.5s'
grep -iE '0002014:|0010010:|0014000:' /sys/kernel/debug/regmap/1-0041/registers | head -3
sleep 1
echo '=== at 1.5s'
grep -iE '0002014:|0010010:|0014000:' /sys/kernel/debug/regmap/1-0041/registers | head -3
wait $APID
amixer -c 0 cset "name='TERT_MI2S_RX Audio Mixer MultiMedia1'" 0 >/dev/null 2>&1
sleep 0.5
echo '=== dmesg'
dmesg | grep -iE 'cs35l41|q6asm|q6afe|asoc' | tail -20
