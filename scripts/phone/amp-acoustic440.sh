#!/bin/sh
amixer -c 0 cget "name='SPK Digital PCM Volume'" | tail -2
amixer -c 0 cget "name='RCV Digital PCM Volume'" | tail -2
python3 - <<'PY'
import struct, math, wave
sr=48000; n=sr*4
fr=bytearray()
for i in range(n):
    v=int(30000*math.sin(2*math.pi*440*i/sr)); fr+=struct.pack('<hh',v,v)
w=wave.open('/tmp/tone440.wav','wb'); w.setnchannels(2); w.setsampwidth(2); w.setframerate(sr); w.writeframes(bytes(fr)); w.close()
PY
amixer -c 0 cset "name='MultiMedia3 Mixer VA_CODEC_DMA_TX_0'" 1 >/dev/null 2>&1
amixer -c 0 cset "name='VA DEC0 MUX'" VA_DMIC >/dev/null 2>&1
amixer -c 0 cset "name='VA DMIC MUX0'" DMIC0 >/dev/null 2>&1
amixer -c 0 cset "name='VA_AIF1_CAP Mixer DEC0'" 1 >/dev/null 2>&1
amixer -c 0 cset "name='TERT_MI2S_RX Audio Mixer MultiMedia1'" 1 >/dev/null 2>&1
arecord -D hw:0,2 -f S16_LE -r 48000 -c 1 -d 4 /tmp/cap440.wav >/dev/null 2>&1 &
sleep 0.4
aplay -D hw:0,0 -q /tmp/tone440.wav >/dev/null 2>&1
wait
amixer -c 0 cset "name='TERT_MI2S_RX Audio Mixer MultiMedia1'" 0 >/dev/null 2>&1
amixer -c 0 cset "name='VA_AIF1_CAP Mixer DEC0'" 0 >/dev/null 2>&1
amixer -c 0 cset "name='MultiMedia3 Mixer VA_CODEC_DMA_TX_0'" 0 >/dev/null 2>&1
python3 - <<'PY'
import wave, struct, math
w=wave.open('/tmp/cap440.wav'); n=w.getnframes(); d=w.readframes(n); w.close()
s=struct.unpack('<%dh' % (len(d)//2), d[:len(d)//2*2])
def mag(freq):
    w0=2*math.pi*freq/48000; c=2*math.cos(w0); a=b=0.0
    for x in s:
        z=x+c*a-b; b,a=a,z
    return math.sqrt(max(a*a+b*b-c*a*b,0))/(len(s)/2)
rms=math.sqrt(sum(x*x for x in s)/len(s))
print('rms',round(rms,1),'mag440',round(mag(440),1),'mag1000',round(mag(1000),1))
PY
