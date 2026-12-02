#!/bin/sh
export XDG_RUNTIME_DIR=/run/user/10000
export DBUS_SESSION_BUS_ADDRESS=unix:path=/run/user/10000/bus
echo '=== restart pulseaudio'
runuser -u user -- env XDG_RUNTIME_DIR=$XDG_RUNTIME_DIR PULSE_SERVER=unix:/run/user/10000/pulse/native pulseaudio -k 2>&1
sleep 2
pgrep -a pulseaudio | head -2
runuser -u user -- env XDG_RUNTIME_DIR=$XDG_RUNTIME_DIR pulseaudio --start 2>&1 | tail -2
sleep 2
echo '=== cards'
runuser -u user -- env XDG_RUNTIME_DIR=$XDG_RUNTIME_DIR PULSE_SERVER=unix:/run/user/10000/pulse/native pactl list short cards 2>&1
echo '=== sinks'
runuser -u user -- env XDG_RUNTIME_DIR=$XDG_RUNTIME_DIR PULSE_SERVER=unix:/run/user/10000/pulse/native pactl list short sinks 2>&1
echo '=== sources'
runuser -u user -- env XDG_RUNTIME_DIR=$XDG_RUNTIME_DIR PULSE_SERVER=unix:/run/user/10000/pulse/native pactl list short sources 2>&1
echo '=== log'
journalctl -b _UID=10000 --no-pager -o cat 2>&1 | grep -i 'pulseaudio' | tail -12
