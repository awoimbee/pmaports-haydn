#!/bin/sh
for u in user greetd; do
	id=$(id -u $u)
	runuser -u $u -- env XDG_RUNTIME_DIR=/run/user/$id systemctl --user stop pulseaudio.socket pulseaudio.service 2>/dev/null
done
pkill -x pulseaudio; sleep 1; pkill -9 -x pulseaudio; sleep 1
echo "pulseaudio left: $(pgrep -x pulseaudio | wc -l)"
an() { python3 - "$1" <<'PY'
import wave, struct, math, sys
w=wave.open(sys.argv[1]); sr=w.getframerate(); d=w.readframes(w.getnframes()); w.close()
s=struct.unpack('<%dh' % (len(d)//2), d[:len(d)//2*2])[int(0.6*48000):]
def g(seg, f):
    c=2*math.cos(2*math.pi*f/48000); a=b=0.0
    for x in seg: a, b = x + c*a - b, a
    return math.sqrt(max(a*a+b*b-c*a*b,0))/(len(seg)/2)
print('rms %7.1f mag440 %5.1f zeros %5.1f%%' % (math.sqrt(sum(v*v for v in s)/len(s)), g(s,440), 100.0*sum(1 for v in s if v==0)/len(s)))
PY
}
amixer -c 0 cset "name='VA DEC0 MUX'" VA_DMIC >/dev/null
amixer -c 0 cset "name='VA_AIF1_CAP Mixer DEC0'" 1 >/dev/null
amixer -c 0 cset "name='MultiMedia3 Mixer VA_CODEC_DMA_TX_0'" 1 >/dev/null
amixer -c 0 cset "name='TERT_MI2S_RX Audio Mixer MultiMedia1'" 1 >/dev/null
amixer -c 0 cset "name='SPK Digital PCM Volume'" 913 >/dev/null; amixer -c 0 cset "name='RCV Digital PCM Volume'" 1 >/dev/null
for i in 0 3; do
	amixer -c 0 cset "name='VA DMIC MUX0'" DMIC$i >/dev/null
	arecord -D hw:0,2 -f S16_LE -r 48000 -c 1 -d 4 /tmp/s$i.wav >/dev/null 2>&1 &
	sleep 0.6; aplay -D hw:0,0 -q /tmp/t440.wav >/dev/null 2>&1; wait
	printf 'DMIC%s during tone: ' $i; an /tmp/s$i.wav
done
amixer -c 0 cset "name='VA DMIC MUX0'" DMIC0 >/dev/null
amixer -c 0 cset "name='SPK Digital PCM Volume'" 817 >/dev/null; amixer -c 0 cset "name='RCV Digital PCM Volume'" 817 >/dev/null
