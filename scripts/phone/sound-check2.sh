#!/bin/sh
echo '=== dmesg cs35l41/asoc'
dmesg | grep -iE 'cs35l41|asoc|Enable|PUP|backend' | tail -20
echo
echo '=== play with runtime/regs sampled'
python3 - <<'PY'
import struct, math, wave
sr=48000; n=sr*6
fr=bytearray()
for i in range(n):
    v=int(9000*math.sin(2*math.pi*1000*i/sr)); fr+=struct.pack('<hh',v,v)
w=wave.open('/tmp/tone6.wav','wb'); w.setnchannels(2); w.setsampwidth(2); w.setframerate(sr); w.writeframes(bytes(fr)); w.close()
PY
amixer -c 0 cset "name='PRI_MI2S_RX Audio Mixer MultiMedia1'" 1 >/dev/null
aplay -D hw:0,0 -q /tmp/tone6.wav &
AP=$!
sleep 1
for d in 1-0040 1-0041; do
  echo "--- $d runtime=$(cat /sys/bus/i2c/devices/$d/power/runtime_status)"
  grep -E '^0002014:|^0002018:|^00010010:|^00010014:' /sys/kernel/debug/regmap/$d/registers
done
sleep 1
echo '=== dmesg during play'
dmesg | grep -iE 'cs35l41|Enable|asoc' | tail -6
wait $AP
amixer -c 0 cset "name='PRI_MI2S_RX Audio Mixer MultiMedia1'" 0 >/dev/null
