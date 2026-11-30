#!/bin/sh
amixer -c 0 cset "name='TERT_MI2S_RX Audio Mixer MultiMedia1'" 1 >/dev/null 2>&1
( aplay -D hw:0,0 -q /tmp/t3.wav >/dev/null 2>&1 ) &
sleep 1
echo '=== pcm status'
cat /proc/asound/card0/pcm0p/sub0/status 2>&1 | head -5
echo '=== amp 1-0041 during playback'
for r in 0002014 0010010 0002c04 0014000 0014004; do
  grep -i "^$r:" /sys/kernel/debug/regmap/1-0041/registers 2>/dev/null
done
echo '=== amp 1-0040 during playback'
for r in 0002014 0010010 0002c04 0014000; do
  grep -i "^$r:" /sys/kernel/debug/regmap/1-0040/registers 2>/dev/null
done
wait
amixer -c 0 cset "name='TERT_MI2S_RX Audio Mixer MultiMedia1'" 0 >/dev/null 2>&1
echo '=== done'
