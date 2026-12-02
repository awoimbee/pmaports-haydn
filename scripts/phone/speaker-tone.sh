#!/bin/sh
id=$(id -u user)
P="runuser -u user -- env XDG_RUNTIME_DIR=/run/user/$id"
python3 - <<'PY'
import struct, math, wave
sr=48000; fr=bytearray()
for k in range(3):
    for i in range(int(sr*0.6)):
        v=int(16000*math.sin(2*math.pi*660*i/sr)); fr+=struct.pack('<hh',v,v)
    fr+=bytes(int(sr*0.4)*4)
w=wave.open('/tmp/beeps.wav','wb'); w.setnchannels(2); w.setsampwidth(2); w.setframerate(sr); w.writeframes(bytes(fr)); w.close()
PY
chmod 644 /tmp/beeps.wav
$P pactl set-sink-volume @DEFAULT_SINK@ 60%
$P paplay /tmp/beeps.wav; echo "paplay exit $?"
