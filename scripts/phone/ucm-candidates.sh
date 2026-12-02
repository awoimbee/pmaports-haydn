#!/bin/sh
CONF=/tmp/Xiaomi_Mi_11i.conf
for d in sm8250 snd-sm8250 platform-sound sound X11i; do
  mkdir -p /usr/share/alsa/ucm2/conf.d/$d
  cp "$CONF" "/usr/share/alsa/ucm2/conf.d/$d/Xiaomi Mi 11i.conf"
  cp "$CONF" "/usr/share/alsa/ucm2/conf.d/$d/$d.conf"
done
mkdir -p "/usr/share/alsa/ucm2/Xiaomi Mi 11i"
cp "$CONF" "/usr/share/alsa/ucm2/Xiaomi Mi 11i/Xiaomi Mi 11i.conf"
mkdir -p /usr/share/alsa/ucm2/conf.virt.d
cp "$CONF" /usr/share/alsa/ucm2/conf.virt.d/X11i.conf
echo '=== hw:0'
alsaucm -c hw:0 list verbs 2>&1 | head -8
echo '=== X11i'
alsaucm -c X11i list verbs 2>&1 | head -8
