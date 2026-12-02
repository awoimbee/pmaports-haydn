#!/bin/sh
U=$(id -u user)
export XDG_RUNTIME_DIR=/run/user/$U
P="runuser -u user -- env XDG_RUNTIME_DIR=$XDG_RUNTIME_DIR"
echo "== uptime $(cut -d' ' -f1 /proc/uptime)"
echo "== sound server"; pgrep -a 'pipewire|pulseaudio|wireplumber' | cut -c1-80
echo "== ucm"; alsaucm -c hw:0 list _verbs 2>&1 | head -3; alsaucm -c hw:0 list _devices/HiFi 2>&1 | head -6
echo "== cards"; $P pactl list short cards 2>&1
echo "== sinks"; $P pactl list short sinks 2>&1
echo "== sources"; $P pactl list short sources 2>&1 | grep -v monitor
echo "== default"; $P pactl get-default-sink 2>&1
echo "== log"; journalctl -b _UID=$U --no-pager -o cat 2>/dev/null | grep -iE 'alsa|ucm|profile|card' | tail -6
