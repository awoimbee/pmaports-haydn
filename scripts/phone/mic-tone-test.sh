#!/bin/sh
python3 - <<'PY'
import struct, math, wave
sr = 48000; n = sr*5
fr = bytearray()
for i in range(n):
    v = int(12000*math.sin(2*math.pi*1000*i/sr))
    fr += struct.pack('<hh', v, v)
w = wave.open('/tmp/tone.wav','wb'); w.setnchannels(2); w.setsampwidth(2); w.setframerate(sr)
w.writeframes(bytes(fr)); w.close()
print('tone ok')
PY

amixer -c 0 cset "name='MultiMedia3 Mixer VA_CODEC_DMA_TX_0'" 1 >/dev/null
amixer -c 0 cset "name='VA DEC0 MUX'" VA_DMIC >/dev/null
amixer -c 0 cset "name='VA_AIF1_CAP Mixer DEC0'" 1 >/dev/null
amixer -c 0 cset "name='VA DMIC MUX0'" DMIC0 >/dev/null

echo '=== quiet (2 s)'
arecord -D hw:0,2 -f S16_LE -c 1 -r 48000 -d 2 /tmp/q3.wav 2>/dev/null

amixer -c 0 cset "name='PRI_MI2S_RX Audio Mixer MultiMedia1'" 1 >/dev/null
aplay -D hw:0,0 -q /tmp/tone.wav &
AP=$!
sleep 0.6
echo '=== with tone (4 s)'
arecord -D hw:0,2 -f S16_LE -c 1 -r 48000 -d 4 /tmp/t3.wav 2>/dev/null
wait $AP 2>/dev/null
amixer -c 0 cset "name='PRI_MI2S_RX Audio Mixer MultiMedia1'" 0 >/dev/null
amixer -c 0 cset "name='VA_AIF1_CAP Mixer DEC0'" 0 >/dev/null
amixer -c 0 cset "name='MultiMedia3 Mixer VA_CODEC_DMA_TX_0'" 0 >/dev/null

python3 - <<'PY'
import wave, struct, math
def load(fn):
    w = wave.open(fn); n = w.getnframes(); d = w.readframes(n)
    n = len(d)//2
    return list(struct.unpack('<%dh' % n, d[:2*n]))
for name in ('q3', 't3'):
    v = load('/tmp/%s.wav' % name); n = len(v); mean = sum(v)/n
    ac = [x-mean for x in v]
    rms = math.sqrt(sum(x*x for x in ac)/n)
    peak = max(max(ac), -min(ac))
    sr=48000; f=1000.0; k=2*math.cos(2*math.pi*f/sr); s1=s2=0.0
    for x in ac[:sr]:
        s0=x+k*s1-s2; s2,s1=s1,s0
    mag = math.sqrt(max(0.0, s1*s1+s2*s2-k*s1*s2))/(sr/2)
    print('%s: mean=%.1f peak=%d ac_rms=%.1f 1kHz=%.1f' % (name, mean, peak, rms, mag))
PY
