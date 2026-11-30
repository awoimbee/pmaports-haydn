#!/bin/sh
echo '=== /proc/asound/cards'
cat /proc/asound/cards
echo
echo '=== PCM devices'
cat /proc/asound/pcm
echo
echo '=== /dev/snd'
ls /dev/snd
echo
echo '=== aplay -l'
aplay -l 2>&1 | head -12
echo
echo '=== mixer controls (count)'
amixer -c 0 controls 2>/dev/null | wc -l
amixer -c 0 controls 2>/dev/null | head -8
echo
echo '=== codec DAI links'
cat /proc/asound/card0/codec#0 2>/dev/null | head -6 || ls /proc/asound/card0/
echo
echo '=== jack'
dmesg | grep -i 'headset jack' | tail -2
