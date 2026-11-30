#!/bin/sh
amixer -c 0 cset "name='SPK Digital PCM Volume'" 817 2>&1 | tail -1
amixer -c 0 cset "name='RCV Digital PCM Volume'" 817 2>&1 | tail -1
python3 - <<'PY'
import struct, math, wave
sr=48000; n=sr*10
fr=bytearray()
for i in range(n):
    v=int(30000*math.sin(2*math.pi*440*i/sr)); fr+=struct.pack('<hh',v,v)
w=wave.open('/tmp/tone10.wav','wb'); w.setnchannels(2); w.setsampwidth(2); w.setframerate(sr); w.writeframes(bytes(fr)); w.close()
PY
dmesg -C
amixer -c 0 cset "name='TERT_MI2S_RX Audio Mixer MultiMedia1'" 1 >/dev/null 2>&1
aplay -D hw:0,0 -q /tmp/tone10.wav 2>&1 | tail -2 &
APID=$!
sleep 0.5
echo '=== 0.5s state'
grep -iE '^0002014:|^0010010:' /sys/kernel/debug/regmap/1-0041/registers
cat /proc/asound/card0/pcm0p/sub0/status 2>&1 | head -4
wait $APID
amixer -c 0 cset "name='TERT_MI2S_RX Audio Mixer MultiMedia1'" 0 >/dev/null 2>&1
echo '=== dmesg'
dmesg | grep -iE 'cs35l41|asoc|q6asm' | tail -10
