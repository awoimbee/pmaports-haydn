#!/bin/sh
export XDG_RUNTIME_DIR=/run/user/10000
export DBUS_SESSION_BUS_ADDRESS=unix:path=/run/user/10000/bus
export PULSE_SERVER=unix:/run/user/10000/pulse/native
runuser -u user -- env XDG_RUNTIME_DIR=$XDG_RUNTIME_DIR pulseaudio --start 2>&1 | tail -2
sleep 3
echo '=== cards'
runuser -u user -- env XDG_RUNTIME_DIR=$XDG_RUNTIME_DIR PULSE_SERVER=$PULSE_SERVER pactl list short cards 2>&1
echo '=== sinks'
runuser -u user -- env XDG_RUNTIME_DIR=$XDG_RUNTIME_DIR PULSE_SERVER=$PULSE_SERVER pactl list short sinks 2>&1
echo '=== sources'
runuser -u user -- env XDG_RUNTIME_DIR=$XDG_RUNTIME_DIR PULSE_SERVER=$PULSE_SERVER pactl list short sources 2>&1
echo '=== card profiles'
runuser -u user -- env XDG_RUNTIME_DIR=$XDG_RUNTIME_DIR PULSE_SERVER=$PULSE_SERVER pactl list cards 2>&1 | grep -E 'Name:|Profile|Active Profile|Speaker|output:' | head -20
