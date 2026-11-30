#!/bin/sh
amixer -c 0 cset "name='PRI_MI2S_RX Audio Mixer MultiMedia1'" 1 >/dev/null
aplay -D hw:0,0 -q /tmp/tone.wav 2>/dev/null &
AP=$!
sleep 1
echo '=== 1-0040 irq/pwr'
grep -E '(^|:)010010:|:010010|^10010|2014:|201c:' /sys/kernel/debug/regmap/1-0040/registers | head
echo '=== address format sample (tail)'
tail -6 /sys/kernel/debug/regmap/1-0040/registers
echo '=== all lines with 100'
grep -i '100' /sys/kernel/debug/regmap/1-0040/registers | head -10
wait $AP 2>/dev/null
amixer -c 0 cset "name='PRI_MI2S_RX Audio Mixer MultiMedia1'" 0 >/dev/null
