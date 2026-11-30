#!/bin/sh
mount | grep -q 'debugfs on /sys/kernel/debug' || mount -t debugfs none /sys/kernel/debug
amixer -c 0 cset "name='MultiMedia3 Mixer VA_CODEC_DMA_TX_0'" 1 >/dev/null
amixer -c 0 cset "name='VA DEC0 MUX'" VA_DMIC >/dev/null
amixer -c 0 cset "name='VA_AIF1_CAP Mixer DEC0'" 1 >/dev/null
amixer -c 0 cset "name='VA DMIC MUX0'" DMIC2 >/dev/null
sleep 0.5
echo '=== pinmux (lpass) pins 6-13'
grep -E 'pin (6|7|8|9|10|11|12|13) ' /sys/kernel/debug/pinctrl/33c0000.pinctrl/pinmux-pins 2>&1
echo
echo '=== pinctrl handles'
grep -i -A3 'va\|3370000' /sys/kernel/debug/pinctrl/pinctrl-handles 2>/dev/null | head -40
echo
echo '=== capture'
arecord -D hw:0,2 -f S16_LE -c 1 -r 48000 -d 2 /tmp/dbg.wav 2>&1 | tail -3
echo
echo '=== dmesg tail'
dmesg | tail -20
amixer -c 0 cset "name='VA_AIF1_CAP Mixer DEC0'" 0 >/dev/null
amixer -c 0 cset "name='MultiMedia3 Mixer VA_CODEC_DMA_TX_0'" 0 >/dev/null
