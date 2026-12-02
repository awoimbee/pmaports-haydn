#!/bin/sh
id=$(id -u user)
P="runuser -u user -- env XDG_RUNTIME_DIR=/run/user/$id"
G="runuser -u greetd -- env XDG_RUNTIME_DIR=/run/user/$(id -u greetd)"
for p in "$P" "$G"; do $p pactl suspend-source alsa_input.platform-sound.HiFi__Mic__source 1 2>/dev/null; $p pactl suspend-sink alsa_output.platform-sound.HiFi__Speaker__sink 1 2>/dev/null; done
sleep 0.5
an() { python3 - "$1" <<'PY'
import wave, struct, math, sys
w=wave.open(sys.argv[1]); sr=w.getframerate(); d=w.readframes(w.getnframes()); w.close()
s=struct.unpack('<%dh' % (len(d)//2), d[:len(d)//2*2])
rms=lambda x: math.sqrt(sum(v*v for v in x)/len(x)) if x else 0
m=s[int(0.5*sr):]
print('  %s sr=%d peak %d rms %.1f' % (sys.argv[1], sr, max(abs(v) for v in m) if m else 0, rms(m)))
PY
}
for rate in 48000 44100 48000; do
	arecord -D hw:0,2 -f S16_LE -r $rate -c 1 -d 3 /tmp/mic$rate.wav 2>&1 | grep -v Recording
	an /tmp/mic$rate.wav
done
for p in "$P" "$G"; do $p pactl suspend-source alsa_input.platform-sound.HiFi__Mic__source 0 2>/dev/null; $p pactl suspend-sink alsa_output.platform-sound.HiFi__Speaker__sink 0 2>/dev/null; done
