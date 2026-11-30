#!/bin/sh
python3 - <<'PY'
import struct, math, wave
sr=48000; n=sr*6
fr=bytearray()
for i in range(n):
    v=int(12000*math.sin(2*math.pi*1000*i/sr)); fr+=struct.pack('<hh',v,v)
w=wave.open('/tmp/tone.wav','wb'); w.setnchannels(2); w.setsampwidth(2); w.setframerate(sr); w.writeframes(bytes(fr)); w.close()
PY

setup_va() {
  amixer -c 0 cset "name='MultiMedia3 Mixer VA_CODEC_DMA_TX_0'" 1 >/dev/null
  amixer -c 0 cset "name='VA DEC0 MUX'" VA_DMIC >/dev/null
  amixer -c 0 cset "name='VA_AIF1_CAP Mixer DEC0'" 1 >/dev/null
}
cleanup_va() {
  amixer -c 0 cset "name='VA_AIF1_CAP Mixer DEC0'" 0 >/dev/null
  amixer -c 0 cset "name='MultiMedia3 Mixer VA_CODEC_DMA_TX_0'" 0 >/dev/null
}

setup_va
for d in 0 2 4; do
  amixer -c 0 cset "name='VA DMIC MUX0'" "DMIC$d" >/dev/null
  sleep 0.4
  arecord -D hw:0,2 -f S16_LE -c 1 -r 48000 -d 3 /tmp/m$d.wav 2>/tmp/me$d
  echo "DMIC$d arecord=$? $(tail -1 /tmp/me$d)"
done

amixer -c 0 cset "name='VA DMIC MUX0'" DMIC0 >/dev/null
amixer -c 0 cset "name='PRI_MI2S_RX Audio Mixer MultiMedia1'" 1 >/dev/null
aplay -D hw:0,0 -q /tmp/tone.wav &
AP=$!
sleep 0.6
arecord -D hw:0,2 -f S16_LE -c 1 -r 48000 -d 4 /tmp/mtone.wav 2>/dev/null
wait $AP 2>/dev/null
amixer -c 0 cset "name='PRI_MI2S_RX Audio Mixer MultiMedia1'" 0 >/dev/null
cleanup_va

python3 - <<'PY'
import wave, struct, math
def load(f):
    w=wave.open(f); n=w.getnframes(); d=w.readframes(n); n=len(d)//2
    return list(struct.unpack('<%dh'%n,d[:2*n]))
def stats(f):
    v=load(f); n=len(v); m=sum(v)/n; ac=[x-m for x in v]
    rms=math.sqrt(sum(x*x for x in ac)/n)
    sr=48000; k=2*math.cos(2*math.pi*1000/sr); s1=s2=0.0
    for x in ac[:sr]:
        s0=x+k*s1-s2; s2,s1=s1,s0
    mag=math.sqrt(max(0.0,s1*s1+s2*s2-k*s1*s2))/(sr/2)
    return n,m,max(max(ac),-min(ac)),rms,mag
for f in ('/tmp/m0.wav','/tmp/m2.wav','/tmp/m4.wav','/tmp/mtone.wav'):
    try:
        n,m,p,r,mag=stats(f)
        print('%-14s n=%d mean=%.1f peak=%d rms=%.1f 1kHz=%.1f' % (f.split('/')[-1],n,m,p,r,mag))
    except Exception as e:
        print(f, 'ERR', e)
PY
