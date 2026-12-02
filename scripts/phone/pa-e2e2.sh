#!/bin/sh
id=$(id -u user)
P="runuser -u user -- env XDG_RUNTIME_DIR=/run/user/$id"
an() { python3 - "$1" <<'PY'
import wave, struct, math, sys
w=wave.open(sys.argv[1]); sr=w.getframerate(); ch=w.getnchannels(); d=w.readframes(w.getnframes()); w.close()
s=struct.unpack('<%dh' % (len(d)//2), d[:len(d)//2*2])[::ch]
def g(seg, f):
    c=2*math.cos(2*math.pi*f/sr); a=b=0.0
    for x in seg: a, b = x + c*a - b, a
    return math.sqrt(max(a*a+b*b-c*a*b,0))/(len(seg)/2)
rms=lambda x: math.sqrt(sum(v*v for v in x)/len(x)) if x else 0
mid=s[int(1.2*sr):int(3.0*sr)]
print('  %s: %.1fs sr=%d  peak %d  rms %.0f  mag1k %.1f' % (sys.argv[1], len(s)/sr, sr, max(abs(v) for v in s) if s else 0, rms(mid), g(mid,1000)))
PY
}
echo "== raw ALSA, PA running (hw:0,2 is busy?)"
arecord -D hw:0,2 -f S16_LE -r 48000 -c 1 -d 1 /tmp/raw.wav 2>&1 | tail -1
echo "== pa: timed record while playing"
rm -f /tmp/pa2.wav
$P sh -c 'timeout 4.5 parec --channels=1 --rate=48000 --format=s16le --raw > /tmp/pa2.raw' &
sleep 0.6
$P paplay /tmp/t1k.wav
wait
python3 - <<'PY'
import wave
d=open('/tmp/pa2.raw','rb').read()
w=wave.open('/tmp/pa2.wav','wb'); w.setnchannels(1); w.setsampwidth(2); w.setframerate(48000); w.writeframes(d); w.close()
PY
an /tmp/pa2.wav
echo "== pa: talk/ambient 3s, no playback"
$P sh -c 'timeout 3 parec --channels=1 --rate=48000 --format=s16le --raw > /tmp/pa3.raw'
python3 -c "
import wave; d=open('/tmp/pa3.raw','rb').read(); w=wave.open('/tmp/pa3.wav','wb'); w.setnchannels(1); w.setsampwidth(2); w.setframerate(48000); w.writeframes(d); w.close()"
an /tmp/pa3.wav
