#!/bin/sh
[ -f /tmp/t3.wav ] || python3 - <<'PY'
import struct, math, wave
sr=48000; n=sr*3
fr=bytearray()
for i in range(n):
    v=int(9000*math.sin(2*math.pi*1000*i/sr)); fr+=struct.pack('<hh',v,v)
w=wave.open('/tmp/t3.wav','wb'); w.setnchannels(2); w.setsampwidth(2); w.setframerate(sr); w.writeframes(bytes(fr)); w.close()
PY
dmesg -C
amixer -c 0 cset "name='TERT_TDM_RX_0 Audio Mixer MultiMedia1'" 1 >/dev/null 2>&1
echo '--- S16'
aplay -D hw:0,0 -q /tmp/t3.wav 2>&1 | tail -3
echo '--- speaker-test default'
speaker-test -D hw:0,0 -c 2 -r 48000 -t sine -l 1 2>&1 | tail -3
amixer -c 0 cset "name='TERT_TDM_RX_0 Audio Mixer MultiMedia1'" 0 >/dev/null 2>&1
echo
echo '=== dmesg'
dmesg | grep -iE 'cs35l41|asoc|TDM|DBG3|q6asm|q6afe' | tail -25
