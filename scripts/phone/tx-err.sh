#!/bin/sh
amixer -c 0 cset "name='MultiMedia1 Mixer TX_CODEC_DMA_TX_3'" 1 >/dev/null 2>&1
amixer -c 0 cset "name='TX_AIF1 CAP Mixer DEC0'" 1 >/dev/null 2>&1
amixer -c 0 cset "name='TX DMIC MUX0'" DMIC0 >/dev/null 2>&1
arecord -D hw:0,0 -f S16_LE -c 1 -r 48000 -d 2 /tmp/qq.wav 2>&1 | tail -2
echo '=== dmesg'
dmesg | tail -25
amixer -c 0 cset "name='TX_AIF1 CAP Mixer DEC0'" 0 >/dev/null 2>&1
amixer -c 0 cset "name='MultiMedia1 Mixer TX_CODEC_DMA_TX_3'" 0 >/dev/null 2>&1
