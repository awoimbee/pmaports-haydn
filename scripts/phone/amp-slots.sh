#!/bin/sh
python3 - <<'PY'
import struct, math, wave
sr=48000; n=sr*8
fr=bytearray()
for i in range(n):
    v=int(30000*math.sin(2*math.pi*440*i/sr)); fr+=struct.pack('<hh',v,v)
w=wave.open('/tmp/tone8.wav','wb'); w.setnchannels(2); w.setsampwidth(2); w.setframerate(sr); w.writeframes(bytes(fr)); w.close()
PY
amixer -c 0 cset "name='SPK Digital PCM Volume'" 913 >/dev/null 2>&1
amixer -c 0 cset "name='RCV Digital PCM Volume'" 913 >/dev/null 2>&1
amixer -c 0 cset "name='TERT_MI2S_RX Audio Mixer MultiMedia1'" 1 >/dev/null 2>&1
aplay -D hw:0,0 -q /tmp/tone8.wav >/dev/null 2>&1 &
sleep 0.8
for d in 1-0040 1-0041; do
  echo "=== $d"
  grep -iE '^(0004800|0004808|0004820|0004830|0004840|0002014):' /sys/kernel/debug/regmap/$d/registers
done
wait
amixer -c 0 cset "name='TERT_MI2S_RX Audio Mixer MultiMedia1'" 0 >/dev/null 2>&1
