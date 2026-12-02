#!/bin/sh
echo '=== RB5 HiFi device values'
grep -n -A6 'SectionDevice' /usr/share/alsa/ucm2/Qualcomm/sm8250/HiFi.conf 2>/dev/null | head -40
echo '=== all PlaybackPCM in ucm2'
grep -rn 'PlaybackPCM' /usr/share/alsa/ucm2/Qualcomm/ 2>/dev/null | head -5
grep -rn 'PlaybackPCM' /usr/share/alsa/ucm2/HDA/ 2>/dev/null | head -3
