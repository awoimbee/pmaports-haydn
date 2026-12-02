#!/bin/sh
for d in sm8250 snd-sm8250; do
  mkdir -p /usr/share/alsa/ucm2/conf.d/$d
  cp /tmp/Xiaomi_Mi_11i.conf "/usr/share/alsa/ucm2/conf.d/$d/Xiaomi Mi 11i.conf"
done
for d in sm8250 snd-sm8250; do
  rm -f /usr/share/alsa/ucm2/conf.d/$d/X11i.conf
done
echo '=== alsaucm X11i'
alsaucm -c X11i list verbs 2>&1 | head -8
echo '=== alsaucm hw:0'
alsaucm -c hw:0 list verbs 2>&1 | head -8
echo '=== devices after verb'
alsaucm -c X11i set _verb HiFi 2>&1 | head -4
alsaucm -c X11i list devices 2>&1 | head -8
