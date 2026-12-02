#!/bin/sh
mkdir -p /usr/share/alsa/ucm2/conf.d/sm8250
rm -f /usr/share/alsa/ucm2/conf.d/sm8250/X11i.conf
install -m644 /tmp/Xiaomi_Mi_11i.conf "/usr/share/alsa/ucm2/conf.d/sm8250/Xiaomi Mi 11i.conf"
ls -l /usr/share/alsa/ucm2/conf.d/sm8250/
echo '=== alsaucm'
alsaucm -c X11i list verbs 2>&1 | head -10
echo '=== set verb / devices'
alsaucm -c X11i set _verb HiFi 2>&1 | head -8
alsaucm -c X11i list devices 2>&1 | head -15
