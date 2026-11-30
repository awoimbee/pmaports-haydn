#!/bin/sh
python3 - <<'PY'
import struct, math, wave
sr=48000; n=sr*5
fr=bytearray()
for i in range(n):
    v=int(30000*math.sin(2*math.pi*440*i/sr)); fr+=struct.pack('<hh',v,v)
w=wave.open('/tmp/tone5.wav','wb'); w.setnchannels(2); w.setsampwidth(2); w.setframerate(sr); w.writeframes(bytes(fr)); w.close()
PY
amixer -c 0 cset "name='TERT_MI2S_RX Audio Mixer MultiMedia1'" 1 >/dev/null 2>&1
aplay -D hw:0,0 -q /tmp/tone5.wav >/dev/null 2>&1 &
sleep 0.05
for t in 0.05 0.15 0.30 0.50 0.80 1.20; do
  echo "--- t=$t"
  for d in 1-0040 1-0041; do
    v=$(awk -F': ' '/^0002014:/{print $2}' /sys/kernel/debug/regmap/$d/registers)
    s=$(awk -F': ' '/^0010010:/{print $2}' /sys/kernel/debug/regmap/$d/registers)
    w=$(awk -F': ' '/^0004800:/{print $2}' /sys/kernel/debug/regmap/$d/registers)
    echo "$d pwr=$v irq1=$s spen=$w"
  done
  sleep 0.10
done
wait
amixer -c 0 cset "name='TERT_MI2S_RX Audio Mixer MultiMedia1'" 0 >/dev/null 2>&1
