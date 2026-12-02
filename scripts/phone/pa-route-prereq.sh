#!/bin/sh
export XDG_RUNTIME_DIR=/run/user/10000
export PULSE_SERVER=unix:/run/user/10000/pulse/native
echo '=== enable route manually'
amixer -c 0 cset "name='TERT_MI2S_RX Audio Mixer MultiMedia1'" 1 2>&1 | tail -1
echo '=== play raw'
aplay -D hw:0,0 /tmp/t.wav 2>&1 | tail -1
echo '=== reload udev detect'
runuser -u user -- env XDG_RUNTIME_DIR=$XDG_RUNTIME_DIR PULSE_SERVER=$PULSE_SERVER pactl unload-module module-udev-detect >/dev/null 2>&1
sleep 1
runuser -u user -- env XDG_RUNTIME_DIR=$XDG_RUNTIME_DIR PULSE_SERVER=$PULSE_SERVER pactl load-module module-udev-detect >/dev/null 2>&1
sleep 3
runuser -u user -- env XDG_RUNTIME_DIR=$XDG_RUNTIME_DIR PULSE_SERVER=$PULSE_SERVER pactl list short cards 2>&1
runuser -u user -- env XDG_RUNTIME_DIR=$XDG_RUNTIME_DIR PULSE_SERVER=$PULSE_SERVER pactl list short sinks 2>&1
echo '=== journal'
journalctl -b _UID=10000 --no-pager -o cat 2>&1 | grep -iE 'module-alsa-card|working profile|Error opening PCM' | tail -4
