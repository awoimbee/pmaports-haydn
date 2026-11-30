#!/bin/sh
echo '=== uptime/kernel'
uptime; uname -r
echo
echo '=== sound cards'
cat /proc/asound/cards 2>&1
cat /proc/asound/pcm 2>&1
echo
echo '=== aplay -l'
aplay -l 2>&1 | head -20
echo
echo '=== ucm: installed alsa packages'
apk info 2>/dev/null | grep -i 'alsa\|ucm\|pulse\|pipewire' | head -20
echo
echo '=== /usr/share/alsa/ucm2 tree (top)'
ls /usr/share/alsa/ucm2 2>&1 | head -20
echo
echo '=== session / audio server'
systemctl --user is-active pipewire 2>&1
systemctl --user is-active pulseaudio 2>&1
ps ax | grep -E 'pipewire|pulseaudio|wireplumber' | grep -v grep
echo
echo '=== mixer controls of interest'
amixer -c 0 controls 2>/dev/null | grep -iE 'RX_CODEC|PRIMARY_MI2S|MultiMedia|CS35L41|SPK|RCV|HPHL|HPHR|MIC|AMIC|DEC' | head -60
