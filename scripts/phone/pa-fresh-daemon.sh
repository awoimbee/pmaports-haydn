#!/bin/sh
export XDG_RUNTIME_DIR=/run/user/10000
runuser -u user -- env -u PULSE_SERVER XDG_RUNTIME_DIR=$XDG_RUNTIME_DIR pulseaudio -k 2>&1 | tail -1
sleep 2
rm -f /home/user/.config/pulse/*.tdb 2>/dev/null
pgrep -a pulseaudio | head -2
runuser -u user -- env -u PULSE_SERVER XDG_RUNTIME_DIR=$XDG_RUNTIME_DIR pulseaudio --start 2>&1 | tail -2
sleep 4
echo '=== cards'
runuser -u user -- env XDG_RUNTIME_DIR=$XDG_RUNTIME_DIR PULSE_SERVER=unix:/run/user/10000/pulse/native pactl list short cards 2>&1
echo '=== sinks'
runuser -u user -- env XDG_RUNTIME_DIR=$XDG_RUNTIME_DIR PULSE_SERVER=unix:/run/user/10000/pulse/native pactl list short sinks 2>&1
echo '=== profiles'
runuser -u user -- env XDG_RUNTIME_DIR=$XDG_RUNTIME_DIR PULSE_SERVER=unix:/run/user/10000/pulse/native pactl list cards 2>&1 | grep -E 'Name:|Active Profile|HiFi|sinks:' | head -20
echo '=== journal new'
journalctl -b _UID=10000 --no-pager -o short 2>&1 | tail -6
