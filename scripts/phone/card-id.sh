#!/bin/sh
echo '=== card id'
cat /sys/class/sound/card0/id
cat /sys/class/sound/card0/name 2>/dev/null
ls /sys/class/sound/card0/
echo '=== alsa-ucm-conf'
apk info -e alsa-ucm-conf 2>&1
ls /usr/share/alsa/ucm2/conf.d/sm8250/ 2>&1
echo '=== pipewire config'
ls /usr/share/wireplumber/ 2>/dev/null | head
