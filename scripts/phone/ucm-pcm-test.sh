#!/bin/sh
python3 - <<'PY'
import struct, math, wave
sr=48000; n=sr*2
fr=bytearray()
for i in range(n):
    v=int(30000*math.sin(2*math.pi*440*i/sr)); fr+=struct.pack('<hh',v,v)
w=wave.open('/tmp/tone_pa.wav','wb'); w.setnchannels(2); w.setsampwidth(2); w.setframerate(sr); w.writeframes(bytes(fr)); w.close()
PY
alsaucm -c hw:0 set _verb HiFi 2>&1 | head -3
echo '=== aplay hw:X11i,0'
aplay -D "hw:X11i,0" -f S16_LE -r 48000 -c 2 /tmp/tone_pa.wav 2>&1 | tail -3
echo '=== aplay _ucm0001.hw:X11i,0'
aplay -D "_ucm0001.hw:X11i,0" -f S16_LE -r 48000 -c 2 /tmp/tone_pa.wav 2>&1 | tail -3
echo '=== aplay _ucm0001.hw:X11i,0 44.1k'
aplay -D "_ucm0001.hw:X11i,0" -f S16_LE -r 44100 -c 2 /tmp/tone_pa.wav 2>&1 | tail -3
