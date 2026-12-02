#!/bin/sh
mkdir -p /usr/share/alsa/ucm2/conf.d/snd-sm8250
cp "/usr/share/alsa/ucm2/conf.d/sm8250/Xiaomi Mi 11i.conf" "/usr/share/alsa/ucm2/conf.d/snd-sm8250/Xiaomi Mi 11i.conf"
echo '=== alsaucm hw:0'
alsaucm -c hw:0 list verbs 2>&1 | head -10
echo '=== set verb/devices'
alsaucm -c hw:0 set _verb HiFi 2>&1 | head -5
alsaucm -c hw:0 list devices 2>&1 | head -10
