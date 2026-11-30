#!/bin/sh
echo '=== uptime'; uptime
python3 - <<'PY'
import struct, math, wave
sr=48000; n=sr*4
fr=bytearray()
for i in range(n):
    v=int(9000*math.sin(2*math.pi*1000*i/sr)); fr+=struct.pack('<hh',v,v)
w=wave.open('/tmp/tone.wav','wb'); w.setnchannels(2); w.setsampwidth(2); w.setframerate(sr); w.writeframes(bytes(fr)); w.close()
print('tone ok')
PY
echo '=== disable DSP preload (plain path)'
for c in "RCV DSP1 Preload Switch" "SPK DSP1 Preload Switch"; do
  amixer -c 0 cset "name='$c'" 0 2>&1 | tail -1
done
echo '=== play 4 s tone'
amixer -c 0 cset "name='PRI_MI2S_RX Audio Mixer MultiMedia1'" 1 >/dev/null
aplay -D hw:0,0 -q /tmp/tone.wav 2>&1 | tail -2
amixer -c 0 cset "name='PRI_MI2S_RX Audio Mixer MultiMedia1'" 0 >/dev/null
echo '=== dmesg result'
dmesg | grep -iE 'cs35l41|Enable\\(|ASoC.*(fail|error)|PUP|no backend' | tail -12
echo '=== MCLK pin'
grep -E 'pin 123 ' /sys/kernel/debug/pinctrl/f100000.pinctrl/pinmux-pins 2>/dev/null
echo '=== amps'
for d in 1-0040 1-0041; do echo "--- $d"; grep -E '^0002014:|^000201c:|^00010010:' /sys/kernel/debug/regmap/$d/registers 2>/dev/null; done
