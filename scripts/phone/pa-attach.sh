#!/bin/sh
export XDG_RUNTIME_DIR=/run/user/10000
export PULSE_SERVER=unix:/run/user/10000/pulse/native
PID=$(pgrep -o pulseaudio)
echo "pulseaudio pid=$PID"
timeout 8 strace -f -p $PID -o /tmp/pa3.strace -e trace=openat,newfstatat &
SPID=$!
sleep 1
runuser -u user -- env XDG_RUNTIME_DIR=$XDG_RUNTIME_DIR PULSE_SERVER=$PULSE_SERVER pactl unload-module module-udev-detect >/dev/null 2>&1
sleep 1
runuser -u user -- env XDG_RUNTIME_DIR=$XDG_RUNTIME_DIR PULSE_SERVER=$PULSE_SERVER pactl load-module module-udev-detect >/dev/null 2>&1
sleep 3
wait $SPID 2>/dev/null
echo '=== ucm lookups'
grep -i 'ucm2' /tmp/pa3.strace | grep -v ENOENT | head -20
echo '=== failed lookups (ENOENT near ucm2)'
grep -i 'ucm2' /tmp/pa3.strace | head -30
