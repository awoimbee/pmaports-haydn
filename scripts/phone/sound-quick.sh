#!/bin/sh
echo '=== uptime'; uptime
python3 - <<'PY'
import struct, math, wave
sr=48000; n=sr*5
fr=bytearray()
for i in range(n):
    v=int(9000*math.sin(2*math.pi*1000*i/sr)); fr+=struct.pack('<hh',v,v)
w=wave.open('/tmp/tone6.wav','wb'); w.setnchannels(2); w.setsampwidth(2); w.setframerate(sr); w.writeframes(bytes(fr)); w.close()
PY
amixer -c 0 cset "name='RCV DSP1 Preload Switch'" 0 >/dev/null 2>&1
amixer -c 0 cset "name='SPK DSP1 Preload Switch'" 0 >/dev/null 2>&1
amixer -c 0 cset "name='PRI_MI2S_RX Audio Mixer MultiMedia1'" 1 >/dev/null
aplay -D hw:0,0 -q /tmp/tone6.wav 2>&1 | tail -2
amixer -c 0 cset "name='PRI_MI2S_RX Audio Mixer MultiMedia1'" 0 >/dev/null
echo '=== dmesg'
dmesg | grep -iE 'cs35l41|boost|Enable\\(|PUP' | tail -8
