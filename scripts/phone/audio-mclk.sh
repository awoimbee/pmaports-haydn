#!/bin/sh
echo '=== MCLK_1 line (idle)'
grep -iE 'MCLK_1|LPASS_HW_MACRO|LPASS_HW_DCODEC' /sys/kernel/debug/clk/clk_summary
echo
echo '=== start playback in background'
dmesg -C
amixer -c 0 cset "name='PRI_MI2S_RX Audio Mixer MultiMedia1'" 1 >/dev/null 2>&1
( aplay -D hw:0,0 -q /tmp/t3.wav >/dev/null 2>&1 ) &
sleep 1
echo '--- MCLK during playback'
grep -iE 'MCLK_1|LPASS_HW_MACRO|LPASS_HW_DCODEC' /sys/kernel/debug/clk/clk_summary
echo '--- gpio123 state'
cat /sys/kernel/debug/pinctrl/*/pinconf-groups 2>/dev/null | grep -A3 -i 'gpio123\|123' | head -12
cat /sys/kernel/debug/gpio 2>/dev/null | grep -iE '123' | head -5
wait
amixer -c 0 cset "name='PRI_MI2S_RX Audio Mixer MultiMedia1'" 0 >/dev/null 2>&1
sleep 1
echo '--- dmesg during/after'
dmesg | tail -20
