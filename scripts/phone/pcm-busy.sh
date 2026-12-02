#!/bin/sh
echo '=== holders'
pgrep -a pulseaudio | head -3
pgrep -a pipewire | head -3
fuser -v /dev/snd/pcmC0D0p 2>&1 | head -5
echo '=== real wav hw:0,0'
aplay -D hw:0,0 /tmp/tone_pa.wav 2>&1 | tail -2
echo '=== real wav hw:X11i,0'
aplay -D hw:X11i,0 /tmp/tone_pa.wav 2>&1 | tail -2
echo '=== raw zero'
aplay -D hw:0,0 -f S16_LE -r 48000 -c 2 -d 1 /dev/zero 2>&1 | tail -2
