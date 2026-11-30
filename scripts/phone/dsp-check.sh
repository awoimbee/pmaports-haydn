#!/bin/sh
echo '=== DSP controls'
amixer -c 0 cget "name='SPK DSP1 Preload Switch'" 2>&1 | tail -2
amixer -c 0 cget "name='RCV DSP1 Preload Switch'" 2>&1 | tail -2
echo '=== dsp dmesg'
dmesg | grep -iE 'cs35l41.*(DSP|Firmware|fw)|wm_adsp|cirrus' | tail -12
echo '=== wmfw files'
ls -l /lib/firmware/cs35l41* 2>&1 | head
echo '=== amp regs'
for r in 0002014 0010010 0002c04; do grep -i "^$r:" /sys/kernel/debug/regmap/1-0041/registers; done
