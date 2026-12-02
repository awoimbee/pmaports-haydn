#!/bin/sh
export XDG_RUNTIME_DIR=/run/user/10000
export DBUS_SESSION_BUS_ADDRESS=unix:path=/run/user/10000/bus
pkill -9 pulseaudio 2>/dev/null
sleep 1
pgrep -a pulseaudio | head -2
timeout 10 runuser -u user -- env XDG_RUNTIME_DIR=$XDG_RUNTIME_DIR DBUS_SESSION_BUS_ADDRESS=$DBUS_SESSION_BUS_ADDRESS strace -f -o /tmp/pa2.strace -e trace=openat pulseaudio --daemonize=no -vv > /tmp/pa2.log 2>&1
echo '=== log'
grep -iE 'alsa|ucm|profile|card' /tmp/pa2.log | tail -20
echo '=== ucm opens'
grep -i ucm2 /tmp/pa2.strace | head -40
