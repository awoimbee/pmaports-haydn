#!/bin/sh
amixer -c 0 cset "name='MultiMedia3 Mixer VA_CODEC_DMA_TX_0'" 1 >/dev/null
amixer -c 0 cset "name='VA DEC0 MUX'" VA_DMIC >/dev/null
amixer -c 0 cset "name='VA_AIF1_CAP Mixer DEC0'" 1 >/dev/null
amixer -c 0 cset "name='VA DMIC MUX0'" DMIC0 >/dev/null
arecord -D hw:0,2 -f S16_LE -c 1 -r 48000 -d 5 /tmp/va6.wav 2>/dev/null &
AR=$!
sleep 1.5
echo '=== regs 0x100 - 0x230'
awk -F: 'strtonum("0x" $2) >= 0x100 && strtonum("0x" $2) <= 0x230' /sys/kernel/debug/regmap/3370000.codec-va_macro/registers 2>/dev/null
echo '=== regs 0x200-0x600 non-zero'
awk -F: 'strtonum("0x" $2) >= 0x200 && strtonum("0x" $2) <= 0x600 { if ($2 !~ /^ *0+$/) print }' /sys/kernel/debug/regmap/3370000.codec-va_macro/registers 2>/dev/null | head -40
wait $AR
amixer -c 0 cset "name='VA_AIF1_CAP Mixer DEC0'" 0 >/dev/null
amixer -c 0 cset "name='MultiMedia3 Mixer VA_CODEC_DMA_TX_0'" 0 >/dev/null
