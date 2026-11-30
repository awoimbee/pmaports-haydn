#!/bin/sh
echo '=== q6afe/lpass dmesg at boot'
dmesg | grep -iE 'q6afe|lpass|AFE ' | tail -25
echo
echo '=== card present'
aplay -l 2>&1 | head -12
echo
echo '=== mclk summary now'
grep -iE 'mclk' /sys/kernel/debug/clk/clk_summary | head -15
echo
echo '=== play 1s and capture new dmesg'
dmesg -C
amixer -c 0 cset "name='PRI_MI2S_RX Audio Mixer MultiMedia1'" 1 >/dev/null 2>&1
aplay -D hw:0,0 -q /tmp/t3.wav 2>&1 | tail -2
amixer -c 0 cset "name='PRI_MI2S_RX Audio Mixer MultiMedia1'" 0 >/dev/null 2>&1
echo '--- new dmesg'
dmesg | grep -iE 'q6afe|lpass|AFE |cs35l41|wcd938x|soundwire' | tail -30
