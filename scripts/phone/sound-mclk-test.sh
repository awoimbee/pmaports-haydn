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
echo '=== DSP preload'
amixer -c 0 cset "name='RCV DSP1 Preload Switch'" 1 2>&1 | tail -1
amixer -c 0 cset "name='SPK DSP1 Preload Switch'" 1 2>&1 | tail -1
sleep 0.5
dmesg | grep -iE 'cs35l41.*(DSP1|Enable|firmware)' | tail -8
echo
echo '=== play'
amixer -c 0 cset "name='PRI_MI2S_RX Audio Mixer MultiMedia1'" 1 >/dev/null
aplay -D hw:0,0 -q /tmp/tone.wav 2>&1 | tail -2
amixer -c 0 cset "name='PRI_MI2S_RX Audio Mixer MultiMedia1'" 0 >/dev/null
echo
echo '=== dmesg play result'
dmesg | grep -iE 'cs35l41|Enable\\(|ASoC.*(fail|error)|PUP' | tail -12
echo
echo '=== MCLK pin state'
grep -E 'pin 123 ' /sys/kernel/debug/pinctrl/f100000.pinctrl/pinmux-pins 2>/dev/null
grep -E 'gpio123 ' /sys/kernel/debug/gpio 2>/dev/null | head -2
