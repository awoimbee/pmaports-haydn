#!/bin/sh
export XDG_RUNTIME_DIR=/run/user/10000
export PULSE_SERVER=unix:/run/user/10000/pulse/native
echo '=== uptime'
cat /proc/uptime
echo '=== raw pcm names (fresh boot)'
for dev in "hw:0,0" "hw:X11i,0" "hw:CARD=X11i,DEV=0"; do
  echo "--- $dev"
  timeout 3 aplay -D "$dev" -f S16_LE -r 48000 -c 2 -d 1 /dev/zero 2>&1 | tail -1
done
echo '=== card status'
cat /proc/asound/card0/pcm0p/sub0/status 2>&1 | head -3
echo '=== pactl cards/sinks'
runuser -u user -- env XDG_RUNTIME_DIR=$XDG_RUNTIME_DIR PULSE_SERVER=$PULSE_SERVER pactl list short cards 2>&1
runuser -u user -- env XDG_RUNTIME_DIR=$XDG_RUNTIME_DIR PULSE_SERVER=$PULSE_SERVER pactl list short sinks 2>&1
echo '=== journal errors'
journalctl -b _UID=10000 --no-pager -o cat 2>&1 | grep -iE 'module-alsa-card|working profile|Error opening PCM|UCM' | tail -8
