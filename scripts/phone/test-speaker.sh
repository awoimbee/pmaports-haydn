#!/bin/sh
echo '=== amp controls before'
for c in 'RCV PCM Source' 'SPK PCM Source' 'RCV Digital PCM Volume' 'SPK Digital PCM Volume' \
         'RCV Analog PCM Volume' 'SPK Analog PCM Volume' 'RCV DSP1 Preload Switch' 'SPK DSP1 Preload Switch'; do
  printf '%s = ' "$c"
  amixer -c 0 sget "$c" 2>/dev/null | tr '\n' ' ' | sed 's/  */ /g'
  echo
done
echo
echo '=== enabling PRI_MI2S_RX <- MultiMedia1'
amixer -c 0 cset "name='PRI_MI2S_RX Audio Mixer MultiMedia1'" 1 2>&1 | tail -1
echo
echo '=== play 2 s 800 Hz sine on hw:0,0'
speaker-test -D hw:0,0 -c 2 -t sine -f 800 -l 1 2>&1 | tail -6
echo "exit=$?"
echo
echo '=== amplitude of CS35L41 playback? dmesg tail'
dmesg | tail -8
echo
echo '=== disable route'
amixer -c 0 cset "name='PRI_MI2S_RX Audio Mixer MultiMedia1'" 0 2>&1 | tail -1
