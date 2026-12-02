#!/bin/sh
amixer -c 0 cset "name='MultiMedia3 Mixer VA_CODEC_DMA_TX_0'" 1 >/dev/null
amixer -c 0 cset "name='TERT_MI2S_RX Audio Mixer MultiMedia1'" 1 >/dev/null
dmesg -C
for i in 1 2 3; do
	printf "cap open %s: " $i
	arecord -D hw:0,2 -f S16_LE -r 48000 -c 1 -s 480 /tmp/r.wav >/dev/null 2>/tmp/r.err && echo ok || cat /tmp/r.err | tail -1
done
for i in 1 2; do
	printf "cap open 44100 %s: " $i
	arecord -D hw:0,2 -f S16_LE -r 44100 -c 1 -s 441 /tmp/r.wav >/dev/null 2>/tmp/r.err && echo ok || cat /tmp/r.err | tail -1
done
for i in 1 2; do
	printf "play open %s: " $i
	aplay -D hw:0,0 -f S16_LE -r 48000 -c 2 -s 480 /dev/zero >/dev/null 2>/tmp/r.err && echo ok || cat /tmp/r.err | tail -1
done
echo "== dmesg"; dmesg | tail -15
