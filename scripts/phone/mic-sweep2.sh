#!/bin/sh
echo "== saved alsa state"; ls -l /var/lib/alsa/ 2>&1; systemctl list-unit-files 2>/dev/null | grep -iE 'alsa' | head -3
an() { python3 - "$1" <<'PY'
import wave, struct, math, sys
w=wave.open(sys.argv[1]); d=w.readframes(w.getnframes()); w.close()
s=struct.unpack('<%dh' % (len(d)//2), d[:len(d)//2*2])[int(0.6*48000):]
print('rms %7.1f zeros %5.1f%%' % (math.sqrt(sum(v*v for v in s)/len(s)), 100.0*sum(1 for v in s if v==0)/len(s)))
PY
}
amixer -c 0 cset "name='TERT_MI2S_RX Audio Mixer MultiMedia1'" 1 >/dev/null
amixer -c 0 cset "name='SPK Digital PCM Volume'" 913 >/dev/null
amixer -c 0 cset "name='RCV Digital PCM Volume'" 913 >/dev/null
for i in 0 1 2 3 4 5; do
	amixer -c 0 cset "name='VA DMIC MUX0'" DMIC$i >/dev/null
	arecord -D hw:0,2 -f S16_LE -r 48000 -c 1 -d 3 /tmp/sw.wav >/dev/null 2>&1 &
	sleep 0.6; aplay -D hw:0,0 -q -d 2 /tmp/t440.wav >/dev/null 2>&1; wait
	printf 'DMIC%s: ' $i; an /tmp/sw.wav
done
amixer -c 0 cset "name='VA DMIC MUX0'" DMIC0 >/dev/null
amixer -c 0 cset "name='SPK Digital PCM Volume'" 817 >/dev/null; amixer -c 0 cset "name='RCV Digital PCM Volume'" 817 >/dev/null
echo "== TX macro DMIC path (WCD938x side), DMIC0 via TX DEC0"
amixer -c 0 cset "name='TX DMIC MUX0'" DMIC0 >/dev/null 2>&1
