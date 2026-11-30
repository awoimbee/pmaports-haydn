#!/bin/sh
python3 - <<'PY'
import struct, math, wave
sr=48000; n=sr*6
fr=bytearray()
for i in range(n):
    v=int(30000*math.sin(2*math.pi*440*i/sr)); fr+=struct.pack('<hh',v,v)
w=wave.open('/tmp/tone6.wav','wb'); w.setnchannels(2); w.setsampwidth(2); w.setframerate(sr); w.writeframes(bytes(fr)); w.close()
PY
echo '=== playback'
amixer -c 0 cset "name='SPK Digital PCM Volume'" 817 >/dev/null 2>&1
amixer -c 0 cset "name='RCV Digital PCM Volume'" 817 >/dev/null 2>&1
amixer -c 0 cset "name='TERT_MI2S_RX Audio Mixer MultiMedia1'" 1 >/dev/null 2>&1
aplay -D hw:0,0 -q /tmp/tone6.wav 2>&1 | tail -1
amixer -c 0 cset "name='TERT_MI2S_RX Audio Mixer MultiMedia1'" 0 >/dev/null 2>&1
echo '=== capture devices'
arecord -l 2>&1 | head -8
echo '=== VA capture controls'
amixer -c 0 controls 2>/dev/null | grep -i 'VA_CODEC_DMA_TX_0' | head -4
echo '=== record 8 s - TALK / MAKE NOISE NOW'
amixer -c 0 cset "name='MultiMedia1 Mixer VA_CODEC_DMA_TX_0'" 1 >/dev/null 2>&1
dmesg -C
arecord -D hw:0,0 -f S16_LE -r 48000 -c 2 -d 8 /tmp/mic.wav 2>&1 | tail -2
amixer -c 0 cset "name='MultiMedia1 Mixer VA_CODEC_DMA_TX_0'" 0 >/dev/null 2>&1
python3 - <<'PY'
import wave, struct, math
try:
    w = wave.open('/tmp/mic.wav'); n=w.getnframes(); d=w.readframes(n); w.close()
    s = struct.unpack('<%dh' % (len(d)//2), d[:len(d)//2*2])
    peak = max(abs(x) for x in s) if s else 0
    rms = int(math.sqrt(sum(x*x for x in s)/len(s))) if s else 0
    print('captured frames', n, 'peak', peak, 'rms', rms)
except Exception as e:
    print('no recording:', e)
PY
echo '=== dmesg'
dmesg | grep -iE 'va-macro|soundwire|wcd|asoc|q6asm|error|fail' | tail -12
