#!/bin/sh
for u in user greetd; do runuser -u $u -- env XDG_RUNTIME_DIR=/run/user/$(id -u $u) sh -c 'pactl suspend-source alsa_input.platform-sound.HiFi__Mic__source 1; pactl suspend-sink alsa_output.platform-sound.HiFi__Speaker__sink 1' 2>/dev/null; done
sleep 0.5
an() { python3 - "$1" <<'PY'
import wave, struct, math, sys
w=wave.open(sys.argv[1]); sr=w.getframerate(); d=w.readframes(w.getnframes()); w.close()
s=struct.unpack('<%dh' % (len(d)//2), d[:len(d)//2*2])
m=s[int(0.6*sr):]
def g(seg, f):
    c=2*math.cos(2*math.pi*f/sr); a=b=0.0
    for x in seg: a, b = x + c*a - b, a
    return math.sqrt(max(a*a+b*b-c*a*b,0))/(len(seg)/2)
rms=math.sqrt(sum(v*v for v in m)/len(m)) if m else 0
print('rms %7.1f  mag440 %6.1f  zeros %5.1f%%' % (rms, g(m,440), 100.0*sum(1 for v in m if v==0)/len(m)))
PY
}
python3 - <<'PY'
import struct, math, wave
sr=48000; n=sr*4; fr=bytearray()
for i in range(n):
    v=int(20000*math.sin(2*math.pi*440*i/sr)); fr+=struct.pack('<hh',v,v)
w=wave.open('/tmp/t440.wav','wb'); w.setnchannels(2); w.setsampwidth(2); w.setframerate(sr); w.writeframes(bytes(fr)); w.close()
w=wave.open('/tmp/sil.wav','wb'); w.setnchannels(2); w.setsampwidth(2); w.setframerate(sr); w.writeframes(bytes(n*4)); w.close()
PY
amixer -c 0 cset "name='RCV Digital PCM Volume'" 817 >/dev/null; amixer -c 0 cset "name='SPK Digital PCM Volume'" 817 >/dev/null
amixer -c 0 cset "name='RCV PCM Source'" ASP >/dev/null; amixer -c 0 cset "name='SPK PCM Source'" ASP >/dev/null
printf 'capture alone            : '; arecord -D hw:0,2 -f S16_LE -r 48000 -c 1 -d 3 /tmp/a.wav >/dev/null 2>&1; an /tmp/a.wav
for what in sil t440; do
	arecord -D hw:0,2 -f S16_LE -r 48000 -c 1 -d 3 /tmp/b.wav >/dev/null 2>&1 &
	sleep 0.3; aplay -D hw:0,0 -q /tmp/$what.wav >/dev/null 2>&1; wait
	printf 'capture during %-9s : ' $what; an /tmp/b.wav
done
printf 'capture alone again      : '; arecord -D hw:0,2 -f S16_LE -r 48000 -c 1 -d 3 /tmp/c.wav >/dev/null 2>&1; an /tmp/c.wav
for u in user greetd; do runuser -u $u -- env XDG_RUNTIME_DIR=/run/user/$(id -u $u) sh -c 'pactl suspend-source alsa_input.platform-sound.HiFi__Mic__source 0; pactl suspend-sink alsa_output.platform-sound.HiFi__Speaker__sink 0' 2>/dev/null; done
