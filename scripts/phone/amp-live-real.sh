#!/bin/sh
echo 1 > /sys/kernel/debug/regmap/1-0040/cache_bypass
echo 1 > /sys/kernel/debug/regmap/1-0041/cache_bypass
python3 - <<'PY'
import struct, math, wave
sr=48000; n=sr*3
fr=bytearray()
for i in range(n):
    v=int(30000*math.sin(2*math.pi*440*i/sr)); fr+=struct.pack('<hh',v,v)
w=wave.open('/tmp/tone440c.wav','wb'); w.setnchannels(2); w.setsampwidth(2); w.setframerate(sr); w.writeframes(bytes(fr)); w.close()
PY
amixer -c 0 cset "name='TERT_MI2S_RX Audio Mixer MultiMedia1'" 1 >/dev/null 2>&1
aplay -D hw:0,0 -q /tmp/tone440c.wav >/dev/null 2>&1 &
sleep 0.7
for d in 1-0040 1-0041; do
  echo "=== $d"
  for r in 0002014 0002018 000201c 0010010 0010018 0010810 0010818 0004800 0004808 0004820 0006418 0002c04; do
    v=$(awk -F': ' -v pat="^$r:" '$0 ~ pat {print $2}' /sys/kernel/debug/regmap/$d/registers)
    echo "$r = $v"
  done
done
wait
amixer -c 0 cset "name='TERT_MI2S_RX Audio Mixer MultiMedia1'" 0 >/dev/null 2>&1
echo 0 > /sys/kernel/debug/regmap/1-0040/cache_bypass
echo 0 > /sys/kernel/debug/regmap/1-0041/cache_bypass
