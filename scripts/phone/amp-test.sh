#!/bin/sh
echo '=== boot info'
uptime
echo '=== l6/l7 state'
grep -A2 -E 'pm8350c_l6|pm8350c_l7' /sys/kernel/debug/regulator/regulator_summary 2>/dev/null | head -12
echo
echo '=== generate tone if missing'
[ -f /tmp/t3.wav ] || python3 - <<'PY'
import struct, math, wave
sr=48000; n=sr*4
fr=bytearray()
for i in range(n):
    v=int(9000*math.sin(2*math.pi*1000*i/sr)); fr+=struct.pack('<hh',v,v)
w=wave.open('/tmp/t3.wav','wb'); w.setnchannels(2); w.setsampwidth(2); w.setframerate(sr); w.writeframes(bytes(fr)); w.close()
PY
echo '=== play'
dmesg -C
amixer -c 0 cset "name='PRI_MI2S_RX Audio Mixer MultiMedia1'" 1 >/dev/null 2>&1
aplay -D hw:0,0 -q /tmp/t3.wav 2>&1 | tail -1
amixer -c 0 cset "name='PRI_MI2S_RX Audio Mixer MultiMedia1'" 0 >/dev/null 2>&1
echo
echo '=== dmesg'
dmesg | grep -iE 'cs35l41|asoc|soundwire' | tail -10
echo
echo '=== l6/l7 after'
grep -A2 -E 'pm8350c_l6|pm8350c_l7' /sys/kernel/debug/regulator/regulator_summary 2>/dev/null | head -12
