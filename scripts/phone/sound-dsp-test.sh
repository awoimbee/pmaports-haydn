#!/bin/sh
echo '=== install cirrus firmware'
mkdir -p /lib/firmware/cirrus
tar xzf /tmp/cs35l41-firmware.tar.gz -C /lib/firmware/cirrus
ls -l /lib/firmware/cirrus/
echo
echo '=== speaker route + DSP preload'
amixer -c 0 cset "name='RCV DSP1 Preload Switch'" 1 2>&1 | tail -1
amixer -c 0 cset "name='SPK DSP1 Preload Switch'" 1 2>&1 | tail -1
sleep 0.5
echo '=== dmesg after preload'
dmesg | grep -iE 'cs35l41|dsp|firmware' | tail -15
echo
echo '=== play 3 s tone on hw:0,0'
amixer -c 0 cset "name='PRI_MI2S_RX Audio Mixer MultiMedia1'" 1 >/dev/null
aplay -D hw:0,0 -q /tmp/tone.wav 2>&1 | tail -3
amixer -c 0 cset "name='PRI_MI2S_RX Audio Mixer MultiMedia1'" 0 >/dev/null
echo
echo '=== dmesg after play'
dmesg | grep -iE 'cs35l41|Enable|ASoC|PUP' | tail -20
echo
echo '=== amp regs'
for d in 1-0040 1-0041; do echo "--- $d"; grep -E '^0002014:|^000201c:|^00010010:|^00010014:' /sys/kernel/debug/regmap/$d/registers 2>/dev/null; done
