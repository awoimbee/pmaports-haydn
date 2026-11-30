#!/bin/sh
D=/sys/kernel/debug/regmap/sdw:3:0:0217:010d:00:3-wcd938x_csr
amixer -c 0 cset "name='MultiMedia3 Mixer VA_CODEC_DMA_TX_0'" 1 >/dev/null
amixer -c 0 cset "name='VA DEC0 MUX'" VA_DMIC >/dev/null
amixer -c 0 cset "name='VA_AIF1_CAP Mixer DEC0'" 1 >/dev/null
amixer -c 0 cset "name='VA DMIC MUX0'" DMIC0 >/dev/null
arecord -D hw:0,2 -f S16_LE -c 1 -r 48000 -d 5 /tmp/bi.wav 2>/dev/null &
AR=$!
sleep 1
echo '=== micbias during capture'
grep -E '^302[2-6]:' $D/registers
sleep 1
echo '=== again'
grep -E '^302[2-6]:' $D/registers
wait $AR
echo '=== after close'
grep -E '^302[2-6]:' $D/registers
amixer -c 0 cset "name='VA_AIF1_CAP Mixer DEC0'" 0 >/dev/null
amixer -c 0 cset "name='MultiMedia3 Mixer VA_CODEC_DMA_TX_0'" 0 >/dev/null
