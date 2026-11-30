#!/bin/sh
echo '=== idle read test 0x2014 / 0x4800 / 0x4820 on 0x40 and 0x41'
for a in 0x40 0x41; do
  p=$(i2ctransfer -y 1 w4@$a 0x00 0x00 0x20 0x14 r4 2>&1)
  s=$(i2ctransfer -y 1 w4@$a 0x00 0x00 0x48 0x00 r4 2>&1)
  r=$(i2ctransfer -y 1 w4@$a 0x00 0x00 0x48 0x20 r4 2>&1)
  echo "$a pwr=$p spen=$s rxslot=$r"
done
echo '=== during playback'
python3 - <<'PY'
import struct, math, wave
sr=48000; n=sr*3
fr=bytearray()
for i in range(n):
    v=int(30000*math.sin(2*math.pi*440*i/sr)); fr+=struct.pack('<hh',v,v)
w=wave.open('/tmp/tone440f.wav','wb'); w.setnchannels(2); w.setsampwidth(2); w.setframerate(sr); w.writeframes(bytes(fr)); w.close()
PY
amixer -c 0 cset "name='TERT_MI2S_RX Audio Mixer MultiMedia1'" 1 >/dev/null 2>&1
aplay -D hw:0,0 -q /tmp/tone440f.wav >/dev/null 2>&1 &
sleep 0.7
for a in 0x40 0x41; do
  for reg in "0x00 0x00 0x20 0x14" "0x00 0x00 0x48 0x00" "0x00 0x00 0x48 0x20" "0x00 0x01 0x00 0x10" "0x00 0x00 0x2c 0x04"; do
    v=$(i2ctransfer -y 1 w4@$a $reg r4 2>&1)
    echo "$a $reg -> $v"
  done
done
wait
amixer -c 0 cset "name='TERT_MI2S_RX Audio Mixer MultiMedia1'" 0 >/dev/null 2>&1
