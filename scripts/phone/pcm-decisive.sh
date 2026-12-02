#!/bin/sh
python3 - <<'PY'
import struct, math, wave
sr=48000; n=sr*2
fr=bytearray()
for i in range(n):
    v=int(30000*math.sin(2*math.pi*440*i/sr)); fr+=struct.pack('<hh',v,v)
w=wave.open('/tmp/t.wav','wb'); w.setnchannels(2); w.setsampwidth(2); w.setframerate(sr); w.writeframes(bytes(fr)); w.close()
PY
for dev in hw:0,0 hw:X11i,0; do
  echo "--- $dev"
  aplay -D "$dev" /tmp/t.wav 2>&1 | tail -2
done
echo '--- alsaucm + _ucm pcm'
alsaucm -c hw:0 set _verb HiFi 2>&1 | head -2
aplay -D "_ucm0001.hw:X11i,0" /tmp/t.wav 2>&1 | tail -2
echo '--- status'
cat /proc/asound/card0/pcm0p/sub0/status 2>&1 | head -2
