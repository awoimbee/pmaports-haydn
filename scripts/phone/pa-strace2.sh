#!/bin/sh
export XDG_RUNTIME_DIR=/run/user/10000
export DBUS_SESSION_BUS_ADDRESS=unix:path=/run/user/10000/bus
runuser -u user -- env XDG_RUNTIME_DIR=$XDG_RUNTIME_DIR pulseaudio -k 2>/dev/null
sleep 1
timeout 10 runuser -u user -- env XDG_RUNTIME_DIR=$XDG_RUNTIME_DIR DBUS_SESSION_BUS_ADDRESS=$DBUS_SESSION_BUS_ADDRESS strace -f -o /tmp/pa.strace -e trace=openat pulseaudio --daemonize=no -vv > /tmp/pa.log 2>&1
echo '=== log tail'
tail -25 /tmp/pa.log
echo '=== ucm opens'
grep -i ucm2 /tmp/pa.strace | head -30
echo '=== card_name refs'
grep -i 'platform-sound\|X11i\|Xiaomi' /tmp/pa.log | head -10
