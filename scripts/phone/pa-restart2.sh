#!/bin/sh
export XDG_RUNTIME_DIR=/run/user/10000
export DBUS_SESSION_BUS_ADDRESS=unix:path=/run/user/10000/bus
export PULSE_SERVER=unix:/run/user/10000/pulse/native
runuser -u user -- env XDG_RUNTIME_DIR=$XDG_RUNTIME_DIR pulseaudio -k 2>&1 | tail -1
sleep 2
pgrep -a pulseaudio | head -2
runuser -u user -- env XDG_RUNTIME_DIR=$XDG_RUNTIME_DIR pulseaudio -D --exit-idle-time=-1 2>&1 | tail -2
sleep 3
echo '=== cards'
runuser -u user -- env XDG_RUNTIME_DIR=$XDG_RUNTIME_DIR PULSE_SERVER=$PULSE_SERVER pactl list short cards 2>&1
echo '=== sinks'
runuser -u user -- env XDG_RUNTIME_DIR=$XDG_RUNTIME_DIR PULSE_SERVER=$PULSE_SERVER pactl list short sinks 2>&1
echo '=== sources'
runuser -u user -- env XDG_RUNTIME_DIR=$XDG_RUNTIME_DIR PULSE_SERVER=$PULSE_SERVER pactl list short sources 2>&1
echo '=== log'
journalctl -b _UID=10000 --no-pager -o cat 2>&1 | grep -i 'module-alsa-card\|Failed to find' | tail -5
