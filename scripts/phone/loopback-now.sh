#!/bin/sh
python3 - <<'PY'
import struct, math, wave
sr=48000; n=sr*4
fr=bytearray()
for i in range(n):
    v=int(10000*math.sin(2*math.pi*1000*i/sr)); fr+=struct.pack('<hh',v,v)
w=wave.open('/tmp/tone.wav','wb'); w.setnchannels(2); w.setsampwidth(2); w.setframerate(sr); w.writeframes(bytes(fr)); w.close()
PY
# mic path
amixer -c 0 cset "name='MultiMedia3 Mixer VA_CODEC_DMA_TX_0'" 1 >/dev/null
amixer -c 0 cset "name='VA DEC0 MUX'" VA_DMIC >/dev/null
amixer -c 0 cset "name='VA_AIF1_CAP Mixer DEC0'" 1 >/dev/null
amixer -c 0 cset "name='VA DMIC MUX0'" DMIC0 >/dev/null
# speaker route
amixer -c 0 cset "name='PRI_MI2S_RX Audio Mixer MultiMedia1'" 1 >/dev/null

aplay -D hw:0,0 -q /tmp/tone.wav &
AP=$!
sleep 0.15
arecord -D hw:0,2 -f S16_LE -c 1 -r 48000 -d 1 /tmp/lb.wav 2>/dev/null
wait $AP 2>/dev/null

amixer -c 0 cset "name='PRI_MI2S_RX Audio Mixer MultiMedia1'" 0 >/dev/null
amixer -c 0 cset "name='VA_AIF1_CAP Mixer DEC0'" 0 >/dev/null
amixer -c 0 cset "name='MultiMedia3 Mixer VA_CODEC_DMA_TX_0'" 0 >/dev/null

python3 - <<'PY'
import wave, struct, math
w=wave.open('/tmp/lb.wav'); n=w.getnframes(); d=w.readframes(n); n=len(d)//2
v=list(struct.unpack('<%dh'%n,d[:2*n]))
m=sum(v)/n; ac=[x-m for x in v]
print('whole: n=%d mean=%.1f rms=%.1f peak=%d' % (n,m,math.sqrt(sum(x*x for x in ac)/n),max(max(ac),-min(ac))))
# 0.25s blocks
for i in range(0, min(n,48000), 12000):
    s=ac[i:i+12000]; k=2*math.cos(2*math.pi*1000/48000); s1=s2=0.0
    for x in s:
        s0=x+k*s1-s2; s2,s1=s1,s0
    mag=math.sqrt(max(0.0,s1*s1+s2*s2-k*s1*s2))/(len(s)/2)
    print('blk %d: rms=%.1f 1kHz=%.1f' % (i//12000, math.sqrt(sum(x*x for x in s)/len(s)), mag))
PY
