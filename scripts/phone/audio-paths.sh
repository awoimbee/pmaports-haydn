#!/bin/sh
echo '=== ucm conf.d entries for sm8250 / Xiaomi'
ls -la /usr/share/alsa/ucm2/conf.d/sm8250 2>&1
find /usr/share/alsa/ucm2 -iname '*Xiaomi*' -o -iname '*11i*' 2>/dev/null
echo
echo '=== Qualcomm UCM dir'
ls /usr/share/alsa/ucm2/Qualcomm 2>&1
echo
echo '=== card id / driver'
cat /proc/asound/card0/id 2>&1
echo
echo '=== mixer controls matching the playback paths'
for pat in PRIMARY_MI2S RX_CODEC_DMA_RX_0 TX_CODEC_DMA_TX_3 VA_CODEC_DMA_TX_0 WSA_CODEC; do
  echo "--- $pat"
  amixer -c 0 controls 2>/dev/null | grep "$pat" | head -12
done
echo
echo '=== CS35L41 / speaker amp controls'
amixer -c 0 controls 2>/dev/null | grep -iE 'RCV |SPK |CS35|Boost|AMP' | head -30
echo
echo '=== dmesg audio'
dmesg | grep -iE 'cs35l41|wcd938|soundwire|sm8250|asoc|snd' | tail -25
