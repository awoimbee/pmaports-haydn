#!/bin/sh
uptime
echo '=== haptics'
grep -c 'pm8350b-haptics' /proc/bus/input/devices
echo '=== sound card + amp'
aplay -l 2>&1 | head -3
grep -iE '^0002014:' /sys/kernel/debug/regmap/1-0040/registers
echo '=== 2 s tone'
python3 - <<'PY'
import struct, math, wave
sr=48000; n=sr*2
fr=bytearray()
for i in range(n):
    v=int(30000*math.sin(2*math.pi*440*i/sr)); fr+=struct.pack('<hh',v,v)
w=wave.open('/tmp/t2.wav','wb'); w.setnchannels(2); w.setsampwidth(2); w.setframerate(sr); w.writeframes(bytes(fr)); w.close()
PY
amixer -c 0 cset "name='TERT_MI2S_RX Audio Mixer MultiMedia1'" 1 >/dev/null 2>&1
aplay -D hw:0,0 -q /tmp/t2.wav 2>&1 | tail -1
amixer -c 0 cset "name='TERT_MI2S_RX Audio Mixer MultiMedia1'" 0 >/dev/null 2>&1
echo '=== errors'
dmesg | grep -iE 'cs35l41.*fail|asoc.*error' | tail -4
