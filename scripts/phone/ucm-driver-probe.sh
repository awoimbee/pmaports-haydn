#!/bin/sh
echo '=== alsaucm hw:0'
alsaucm -c hw:0 list verbs 2>&1 | head -10
echo '=== sys class'
readlink -f /sys/class/sound/card0/device 2>&1
cat /sys/class/sound/card0/device/uevent 2>&1 | head -6
readlink -f /sys/class/sound/card0/device/driver 2>&1
echo '=== try driver dirs'
for d in platform-sound sound sm8250 X11i; do
  mkdir -p /usr/share/alsa/ucm2/conf.d/$d
  cp "/usr/share/alsa/ucm2/conf.d/sm8250/Xiaomi Mi 11i.conf" "/usr/share/alsa/ucm2/conf.d/$d/" 2>/dev/null
done
alsaucm -c hw:0 list verbs 2>&1 | head -8
