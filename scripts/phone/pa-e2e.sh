#!/bin/sh
# Through the user's PulseAudio: play a 1 kHz tone on the default sink and
# record it with the default source.
id=$(id -u user)
P="runuser -u user -- env XDG_RUNTIME_DIR=/run/user/$id"
python3 - <<'PY'
import struct, math, wave
sr=48000; n=sr*3
fr=bytearray()
for i in range(n):
    v=int(20000*math.sin(2*math.pi*1000*i/sr)); fr+=struct.pack('<hh',v,v)
w=wave.open('/tmp/t1k.wav','wb'); w.setnchannels(2); w.setsampwidth(2); w.setframerate(sr); w.writeframes(bytes(fr)); w.close()
PY
chmod 644 /tmp/t1k.wav
rm -f /tmp/pa-rec.wav
echo "default sink: $($P pactl get-default-sink)  source: $($P pactl get-default-source)"
$P pactl set-sink-volume @DEFAULT_SINK@ 70%
$P pactl set-sink-mute @DEFAULT_SINK@ 0
$P sh -c 'parecord --channels=1 --rate=48000 --format=s16le --file-format=wav /tmp/pa-rec.wav & echo $! > /tmp/pa-rec.pid'
sleep 0.5
$P paplay /tmp/t1k.wav; echo "paplay exit $?"
sleep 0.5
kill $(cat /tmp/pa-rec.pid) 2>/dev/null; sleep 0.5
python3 - <<'PY'
import wave, struct, math
w=wave.open('/tmp/pa-rec.wav'); sr=w.getframerate(); d=w.readframes(w.getnframes()); w.close()
s=struct.unpack('<%dh' % (len(d)//2), d[:len(d)//2*2])
def g(seg, f):
    c=2*math.cos(2*math.pi*f/sr); a=b=0.0
    for x in seg:
        a, b = x + c*a - b, a
    return math.sqrt(max(a*a+b*b-c*a*b,0))/(len(seg)/2)
mid=s[int(1.0*sr):int(3.0*sr)]
tail=s[-int(0.3*sr):]
rms=lambda x: math.sqrt(sum(v*v for v in x)/len(x))
print('seconds %.1f  tone: rms %.0f mag1k %.1f  |  after: rms %.0f mag1k %.1f' % (len(s)/sr, rms(mid), g(mid,1000), rms(tail), g(tail,1000)))
PY
