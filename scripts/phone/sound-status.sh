#!/bin/sh
echo '=== MCLK clocks'
grep -iE 'mclk' /sys/kernel/debug/clk/clk_summary | head -12
echo
echo '=== turn off saved DSP preload switches'
alsactl restore 2>/dev/null
amixer -c 0 cset "name='RCV DSP1 Preload Switch'" 0 2>&1 | tail -1
amixer -c 0 cset "name='SPK DSP1 Preload Switch'" 0 2>&1 | tail -1
alsactl store 2>/dev/null
echo
echo '=== play once more, then dump amp status'
amixer -c 0 cset "name='PRI_MI2S_RX Audio Mixer MultiMedia1'" 1 >/dev/null
aplay -D hw:0,0 -q /tmp/tone6.wav 2>/dev/null
amixer -c 0 cset "name='PRI_MI2S_RX Audio Mixer MultiMedia1'" 0 >/dev/null
echo
for d in 1-0040 1-0041; do
  echo "--- $d"
  awk -F': ' '$1 ~ /^0010[0-9a-f][0-9a-f][0-9a-f]$/ {print}' /sys/kernel/debug/regmap/$d/registers 2>/dev/null | head -20
  grep -E '^0010010:|^0010014:|^0010018:|^001001c:|^0010020:' /sys/kernel/debug/regmap/$d/registers 2>/dev/null
done
echo
dmesg | grep -iE 'cs35l41' | tail -4
