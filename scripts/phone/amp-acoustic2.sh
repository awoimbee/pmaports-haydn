#!/bin/sh
python3 - <<'PY'
import struct, math, wave
sr=48000; n=sr*4
fr=bytearray()
for i in range(n):
    v=int(30000*math.sin(2*math.pi*3000*i/sr)); fr+=struct.pack('<hh',v,v)
w=wave.open('/tmp/tone3k.wav','wb'); w.setnchannels(2); w.setsampwidth(2); w.setframerate(sr); w.writeframes(bytes(fr)); w.close()
print('wav written')
PY
amixer -c 0 cset "name='SPK Digital PCM Volume'" 817 2>&1 | tail -1
amixer -c 0 cset "name='RCV Digital PCM Volume'" 817 2>&1 | tail -1
amixer -c 0 cset "name='MultiMedia3 Mixer VA_CODEC_DMA_TX_0'" 1 >/dev/null 2>&1
amixer -c 0 cset "name='VA DEC0 MUX'" VA_DMIC >/dev/null 2>&1
amixer -c 0 cset "name='VA DMIC MUX0'" DMIC0 >/dev/null 2>&1
amixer -c 0 cset "name='VA_AIF1_CAP Mixer DEC0'" 1 >/dev/null 2>&1
amixer -c 0 cset "name='TERT_MI2S_RX Audio Mixer MultiMedia1'" 1 >/dev/null 2>&1
dmesg -C
arecord -D hw:0,2 -f S16_LE -r 48000 -c 1 -d 4 /tmp/cap_tone.wav >/dev/null 2>&1 &
sleep 0.4
echo '--- aplay'
aplay -D hw:0,0 /tmp/tone3k.wav 2>&1 | tail -3
wait
amixer -c 0 cset "name='TERT_MI2S_RX Audio Mixer MultiMedia1'" 0 >/dev/null 2>&1
amixer -c 0 cset "name='VA_AIF1_CAP Mixer DEC0'" 0 >/dev/null 2>&1
amixer -c 0 cset "name='MultiMedia3 Mixer VA_CODEC_DMA_TX_0'" 0 >/dev/null 2>&1
python3 - <<'PY'
import wave, struct, math
w=wave.open('/tmp/cap_tone.wav'); n=w.getnframes(); d=w.readframes(n); w.close()
s=struct.unpack('<%dh' % (len(d)//2), d[:len(d)//2*2])
rms=math.sqrt(sum(x*x for x in s)/len(s)) if s else 0
peak=max(abs(x) for x in s) if s else 0
w0=2*math.pi*3000/48000; c=2*math.cos(w0); a=b=0.0
for x in s:
    z=x+c*a-b; b,a=a,z
mag=math.sqrt(max(a*a+b*b-c*a*b,0))/(len(s)/2) if s else 0
print('frames',n,'peak',peak,'rms',round(rms,1),'mag3k',round(mag,1))
PY
echo '=== dmesg'
dmesg | grep -iE 'cs35l41|asoc|error|fail' | tail -6
