#!/bin/sh
for dev in 0 1 2; do
  echo "--- hw:0,$dev playback"
  aplay -D hw:0,$dev -f S16_LE -r 48000 -c 2 -d 1 /dev/zero 2>&1 | tail -1
done
echo '--- hw:0,0 capture'
arecord -D hw:0,0 -f S16_LE -r 48000 -c 1 -d 1 /tmp/capx.wav 2>&1 | tail -1
echo '--- hw:0,2 capture'
arecord -D hw:0,2 -f S16_LE -r 48000 -c 1 -d 1 /tmp/capy.wav 2>&1 | tail -1
echo '--- dmesg'
dmesg | grep -iE 'asoc|lpass|q6asm|q6afe|sm8250|sound' | tail -10
echo '--- pcm info'
cat /proc/asound/card0/pcm0p/info 2>&1 | head -8
