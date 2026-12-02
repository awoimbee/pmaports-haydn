#!/bin/sh
rm -rf /tmp/parun && mkdir -p /tmp/parun
export XDG_RUNTIME_DIR=/tmp/parun
timeout 8 pulseaudio --daemonize=no -vv --exit-idle-time=-1 > /tmp/pa_root.log 2>&1 &
sleep 6
echo '=== log (card-related)'
grep -iE 'alsa-card|ucm|profile|card|permission|open' /tmp/pa_root.log | tail -40
