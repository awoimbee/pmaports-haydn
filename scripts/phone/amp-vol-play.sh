#!/bin/sh
amixer -c 0 cset "name='SPK Digital PCM Volume'" 817 2>&1 | tail -1
amixer -c 0 cset "name='RCV Digital PCM Volume'" 817 2>&1 | tail -1
amixer -c 0 cset "name='SPK Analog PCM Volume'" 0 2>&1 | tail -1
amixer -c 0 cset "name='RCV Analog PCM Volume'" 0 2>&1 | tail -1
amixer -c 0 cget "name='SPK Digital PCM Volume'" | tail -2
python3 - <<'PY'
import struct, math, wave
sr=48000; n=sr*10
fr=bytearray()
for i in range(n):
    v=int(30000*math.sin(2*math.pi*440*i/sr)); fr+=struct.pack('<hh',v,v)
w=wave.open('/tmp/tone10.wav','wb'); w.setnchannels(2); w.setsampwidth(2); w.setframerate(sr); w.writeframes(bytes(fr)); w.close()
PY
amixer -c 0 cset "name='TERT_MI2S_RX Audio Mixer MultiMedia1'" 1 >/dev/null 2>&1
echo 'playing 440 Hz for 10 s...'
aplay -D hw:0,0 -q /tmp/tone10.wav 2>&1 | tail -2
amixer -c 0 cset "name='TERT_MI2S_RX Audio Mixer MultiMedia1'" 0 >/dev/null 2>&1
echo done
