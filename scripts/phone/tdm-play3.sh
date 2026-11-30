#!/bin/sh
amixer -c 0 cset "name='TERT_TDM_RX_0 Audio Mixer MultiMedia1'" 1 >/dev/null 2>&1
dmesg -C
aplay -D hw:0,0 -v /tmp/t3.wav 2>&1 | tail -8
amixer -c 0 cset "name='TERT_TDM_RX_0 Audio Mixer MultiMedia1'" 0 >/dev/null 2>&1
echo '=== full dmesg'
dmesg | tail -30
echo '=== hw params'
cat /proc/asound/card0/pcm0p/sub0/hw_params 2>&1
