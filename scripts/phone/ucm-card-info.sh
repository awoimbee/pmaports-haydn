#!/bin/sh
echo '=== alsactl info'
alsactl info 2>&1 | head -20
echo '=== stop pulseaudio'
runuser -u user -- env XDG_RUNTIME_DIR=/run/user/10000 pulseaudio -k 2>/dev/null
sleep 1
echo '=== alsaucm hw:0 (card free)'
alsaucm -c hw:0 list verbs 2>&1 | head -8
echo '=== create more candidates'
CONF=/tmp/Xiaomi_Mi_11i.conf
for d in snd-sm8250 sm8250; do
  cp "$CONF" "/usr/share/alsa/ucm2/conf.d/$d/X11i.conf" 2>/dev/null
done
alsaucm -c hw:0 list verbs 2>&1 | head -8
