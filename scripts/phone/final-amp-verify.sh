#!/bin/sh
rm -f /tmp/cap_*.wav
python3 - <<'PY'
import struct, math, wave
sr=48000; n=sr*3
fr=bytearray()
for i in range(n):
    v=int(30000*math.sin(2*math.pi*440*i/sr)); fr+=struct.pack('<hh',v,v)
w=wave.open('/tmp/tone_final.wav','wb'); w.setnchannels(2); w.setsampwidth(2); w.setframerate(sr); w.writeframes(bytes(fr)); w.close()
PY
amixer -c 0 cset "name='VA DEC0 MUX'" VA_DMIC >/dev/null 2>&1
amixer -c 0 cset "name='VA_AIF1_CAP Mixer DEC0'" 1 >/dev/null 2>&1
amixer -c 0 cset "name='MultiMedia3 Mixer VA_CODEC_DMA_TX_0'" 1 >/dev/null 2>&1
amixer -c 0 cset "name='SPK Digital PCM Volume'" 913 >/dev/null 2>&1
amixer -c 0 cset "name='RCV Digital PCM Volume'" 913 >/dev/null 2>&1
amixer -c 0 cset "name='RCV Analog PCM Volume'" 0 >/dev/null 2>&1
amixer -c 0 cset "name='SPK Analog PCM Volume'" 0 >/dev/null 2>&1
amixer -c 0 cset "name='TERT_MI2S_RX Audio Mixer MultiMedia1'" 1 >/dev/null 2>&1
for i in 0 3; do
  amixer -c 0 cset "name='VA DMIC MUX0'" DMIC$i >/dev/null 2>&1
  arecord -D hw:0,2 -f S16_LE -r 48000 -c 1 -d 4 /tmp/cap_final_dmic$i.wav >/dev/null 2>&1 &
  sleep 0.6
  aplay -D hw:0,0 -q /tmp/tone_final.wav >/dev/null 2>&1
  wait
  echo "done dmic$i"
done
amixer -c 0 cset "name='TERT_MI2S_RX Audio Mixer MultiMedia1'" 0 >/dev/null 2>&1
amixer -c 0 cset "name='VA_AIF1_CAP Mixer DEC0'" 0 >/dev/null 2>&1
amixer -c 0 cset "name='MultiMedia3 Mixer VA_CODEC_DMA_TX_0'" 0 >/dev/null 2>&1
amixer -c 0 cset "name='SPK Digital PCM Volume'" 817 >/dev/null 2>&1
amixer -c 0 cset "name='RCV Digital PCM Volume'" 817 >/dev/null 2>&1
python3 - <<'PY'
import wave, struct, math, glob
def g(seg, sr, freq):
    nn=len(seg)
    if not nn: return 0.0
    w=2*math.pi*freq/sr; c=2*math.cos(w); a=b=0.0
    for x in seg:
        z=x+c*a-b; b,a=a,z
    return math.sqrt(max(a*a+b*b-c*a*b,0))/(nn/2)
for path in sorted(glob.glob('/tmp/cap_final_*.wav')):
    w=wave.open(path); n=w.getnframes(); d=w.readframes(n); w.close()
    s=struct.unpack('<%dh' % (len(d)//2), d[:len(d)//2*2])
    rms=math.sqrt(sum(x*x for x in s)/len(s)) if s else 0
    print('%-30s rms=%8.1f mag440=%8.1f' % (path.split('/')[-1], rms, g(s,48000,440)))
PY
