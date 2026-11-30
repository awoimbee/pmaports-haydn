#!/bin/sh
echo '=== amp controls'
for c in "SPK Amp Enable" "RCV Amp Enable" "SPK Digital Mute" "RCV Digital Mute" "SPK DSP1 Preload Switch" "RCV DSP1 Preload Switch"; do
  amixer -c 0 cget "name='$c'" 2>&1 | tail -1
done
echo '=== all SPK controls with values'
amixer -c 0 controls 2>/dev/null | grep -E "name='(SPK|RCV) " | head -30
echo '=== play status'
amixer -c 0 cset "name='TERT_MI2S_RX Audio Mixer MultiMedia1'" 1 >/dev/null 2>&1
aplay -D hw:0,0 -q /tmp/t3.wav 2>&1 | tail -2
cat /proc/asound/card0/pcm0p/sub0/status 2>&1 | head -3
amixer -c 0 cset "name='TERT_MI2S_RX Audio Mixer MultiMedia1'" 0 >/dev/null 2>&1
