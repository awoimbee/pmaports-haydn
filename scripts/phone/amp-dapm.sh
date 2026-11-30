#!/bin/sh
ls /sys/kernel/debug/asoc/ 2>&1 | head
find /sys/kernel/debug/asoc -maxdepth 3 -name '*dapm*' 2>/dev/null | head
echo '=== play and dump widget states'
python3 - <<'PY'
import struct, math, wave
sr=48000; n=sr*3
fr=bytearray()
for i in range(n):
    v=int(30000*math.sin(2*math.pi*440*i/sr)); fr+=struct.pack('<hh',v,v)
w=wave.open('/tmp/tone440d.wav','wb'); w.setnchannels(2); w.setsampwidth(2); w.setframerate(sr); w.writeframes(bytes(fr)); w.close()
PY
amixer -c 0 cset "name='TERT_MI2S_RX Audio Mixer MultiMedia1'" 1 >/dev/null 2>&1
aplay -D hw:0,0 -q /tmp/tone440d.wav >/dev/null 2>&1 &
sleep 0.7
for f in $(find /sys/kernel/debug/asoc -maxdepth 4 -name dapm 2>/dev/null); do
  echo "== $f"
  grep -iE 'Main AMP|SPK|RCV|DAC|Class' "$f" | head -25
done
wait
amixer -c 0 cset "name='TERT_MI2S_RX Audio Mixer MultiMedia1'" 0 >/dev/null 2>&1
