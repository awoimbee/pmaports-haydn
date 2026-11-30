#!/bin/sh
python3 - <<'PY'
import struct, math, wave
sr=48000; n=sr*3
fr=bytearray()
for i in range(n):
    v=int(100000000*math.sin(2*math.pi*1000*i/sr)); fr+=struct.pack('<ii',v,v)
w=wave.open('/tmp/t32.wav','wb'); w.setnchannels(2); w.setsampwidth(4); w.setframerate(sr); w.writeframes(bytes(fr)); w.close()
PY
dmesg -C
amixer -c 0 cset "name='TERT_TDM_RX_0 Audio Mixer MultiMedia1'" 1 >/dev/null 2>&1
echo '--- try S32 WAV'
aplay -D hw:0,0 -q /tmp/t32.wav 2>&1 | tail -2
echo '--- try speaker-test S32'
speaker-test -D hw:0,0 -c 2 -r 48000 -F S32_LE -t sine -l 1 2>&1 | tail -4
amixer -c 0 cset "name='TERT_TDM_RX_0 Audio Mixer MultiMedia1'" 0 >/dev/null 2>&1
echo
echo '=== dmesg'
dmesg | grep -iE 'cs35l41|asoc|TDM|DBG' | tail -18
echo
echo '=== mclk/tdm clocks'
grep -iE 'TERT_TDM_IBIT|TER_TDM|MCLK_1' /sys/kernel/debug/clk/clk_summary | head
