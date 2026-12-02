#!/bin/sh
for u in user greetd; do runuser -u $u -- env XDG_RUNTIME_DIR=/run/user/$(id -u $u) pactl suspend-source alsa_input.platform-sound.HiFi__Mic__source 1 2>/dev/null; done
sleep 0.5
an() { python3 - "$1" <<'PY'
import wave, struct, math, sys
w=wave.open(sys.argv[1]); sr=w.getframerate(); d=w.readframes(w.getnframes()); w.close()
s=struct.unpack('<%dh' % (len(d)//2), d[:len(d)//2*2])
first=next((i for i,v in enumerate(s) if v), None)
m=s[int(0.5*sr):]
rms=math.sqrt(sum(v*v for v in m)/len(m)) if m else 0
print('peak %5d rms %6.1f first_nonzero %s' % (max(abs(v) for v in s) if s else 0, rms, 'none' if first is None else '%.3fs' % (first/sr)))
PY
}
for i in 1 2 3 4; do
	for rate in 48000 44100; do
		arecord -D hw:0,2 -f S16_LE -r $rate -c 1 -d 2 /tmp/f.wav >/dev/null 2>&1
		printf '%s %5d: ' $i $rate; an /tmp/f.wav
	done
done
for u in user greetd; do runuser -u $u -- env XDG_RUNTIME_DIR=/run/user/$(id -u $u) pactl suspend-source alsa_input.platform-sound.HiFi__Mic__source 0 2>/dev/null; done
