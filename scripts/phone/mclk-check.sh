#!/bin/sh
amixer -c 0 cset "name='PRI_MI2S_RX Audio Mixer MultiMedia1'" 1 >/dev/null
aplay -D hw:0,0 -q /tmp/tone6.wav &
AP=$!
sleep 1
echo '=== MCLK_1 during playback'
grep -E 'LPASS_CLK_ID_MCLK_[1-4]' /sys/kernel/debug/clk/clk_summary
echo
echo '=== q6afe vote errors'
dmesg | grep -iE 'AFE failed to vote|0x100f4|cmd = 0x100f' | tail -6
echo
echo '=== sound pinctrl state'
grep -A2 'device: sound current state' /sys/kernel/debug/pinctrl/pinctrl-handles
wait $AP
amixer -c 0 cset "name='PRI_MI2S_RX Audio Mixer MultiMedia1'" 0 >/dev/null
