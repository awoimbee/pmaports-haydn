#!/bin/sh
export XDG_RUNTIME_DIR=/run/user/10000
export PULSE_SERVER=unix:/run/user/10000/pulse/native
runuser -u user -- env XDG_RUNTIME_DIR=$XDG_RUNTIME_DIR PULSE_SERVER=$PULSE_SERVER pactl list short modules 2>&1 | head -12
echo '=== reload udev detect'
runuser -u user -- env XDG_RUNTIME_DIR=$XDG_RUNTIME_DIR PULSE_SERVER=$PULSE_SERVER pactl unload-module module-udev-detect 2>&1
sleep 1
runuser -u user -- env XDG_RUNTIME_DIR=$XDG_RUNTIME_DIR PULSE_SERVER=$PULSE_SERVER pactl load-module module-udev-detect use_ucm=1 2>&1
sleep 3
echo '=== cards'
runuser -u user -- env XDG_RUNTIME_DIR=$XDG_RUNTIME_DIR PULSE_SERVER=$PULSE_SERVER pactl list short cards 2>&1
echo '=== sinks'
runuser -u user -- env XDG_RUNTIME_DIR=$XDG_RUNTIME_DIR PULSE_SERVER=$PULSE_SERVER pactl list short sinks 2>&1
echo '=== log'
journalctl -b _UID=10000 --no-pager -o cat 2>&1 | grep -iE 'module-alsa-card|working profile|ucm' | tail -6
