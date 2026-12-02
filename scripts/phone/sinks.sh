#!/bin/sh
echo "== uptime $(cut -d' ' -f1 /proc/uptime)"
loginctl list-sessions --no-legend | awk '{print $3, $5, $6}'
for u in greetd user; do
	id=$(id -u $u)
	[ -S /run/user/$id/pulse/native ] || [ -S /run/user/$id/pipewire-0 ] || { echo "== $u: no sound server socket"; continue; }
	echo "== $u ($(ps -o user,args | grep -E 'pulseaudio|pipewire-pulse' | grep "^$u" | head -1 | cut -c1-60))"
	runuser -u $u -- env XDG_RUNTIME_DIR=/run/user/$id pactl list short sinks 2>&1
	runuser -u $u -- env XDG_RUNTIME_DIR=/run/user/$id pactl list short sources 2>&1 | grep -v monitor
	runuser -u $u -- env XDG_RUNTIME_DIR=/run/user/$id pactl list cards 2>&1 | grep -E 'Active Profile|HiFi.*available'
done
echo "== errors"; journalctl -b --no-pager -o cat 2>/dev/null | grep -E 'working profile|Error opening PCM' | tail -3
