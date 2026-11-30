#!/bin/sh
D=/sys/kernel/debug/asoc
python3 - <<'PY'
import struct, math, wave
sr=48000; n=sr*3
fr=bytearray()
for i in range(n):
    v=int(30000*math.sin(2*math.pi*440*i/sr)); fr+=struct.pack('<hh',v,v)
w=wave.open('/tmp/tone440e.wav','wb'); w.setnchannels(2); w.setsampwidth(2); w.setframerate(sr); w.writeframes(bytes(fr)); w.close()
PY
amixer -c 0 cset "name='TERT_MI2S_RX Audio Mixer MultiMedia1'" 1 >/dev/null 2>&1
aplay -D hw:0,0 -q /tmp/tone440e.wav >/dev/null 2>&1 &
sleep 0.7
for d in 1-0040 1-0041; do
  f="$D/Xiaomi Mi 11i/cs35l41.$d/dapm"
  echo "=== $f"
  grep -iE 'Main AMP|SPK|RCV|DAC|Class|PCM Source|ASP RX' "$f" | head -30
done
wait
amixer -c 0 cset "name='TERT_MI2S_RX Audio Mixer MultiMedia1'" 0 >/dev/null 2>&1
