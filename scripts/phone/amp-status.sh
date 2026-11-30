#!/bin/sh
amixer -c 0 cset "name='TERT_MI2S_RX Audio Mixer MultiMedia1'" 1 >/dev/null 2>&1
aplay -D hw:0,0 -q /tmp/t3.wav >/dev/null 2>&1 &
sleep 0.4
echo '=== 0.4s all status'
f=/sys/kernel/debug/regmap/1-0041/registers
grep -iE '^(0002014|0002018|000201c|0010010|0010014|0010018|001001c|0010810|0010814|0010818|001081c|0014000|0014004|0006418|0006800|0006804|0002c00|0002c04|0002c08|0002c0c|000742c|0007438):' $f
sleep 1.2
echo '=== 1.6s all status'
grep -iE '^(0002014|0010010|0010018|0010810|0010818|0014000|0006418|0006804):' $f
wait
amixer -c 0 cset "name='TERT_MI2S_RX Audio Mixer MultiMedia1'" 0 >/dev/null 2>&1
