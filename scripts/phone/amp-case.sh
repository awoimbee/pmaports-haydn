#!/bin/sh
python3 - <<'PY'
import struct, math, wave, os
p='/tmp/tone12.wav'
if not os.path.exists(p):
    sr=48000; n=sr*12
    fr=bytearray()
    for i in range(n):
        v=int(30000*math.sin(2*math.pi*440*i/sr)); fr+=struct.pack('<hh',v,v)
    w=wave.open(p,'wb'); w.setnchannels(2); w.setsampwidth(2); w.setframerate(sr); w.writeframes(bytes(fr)); w.close()
PY
CASE=$1
setvol() { amixer -c 0 cset "name='SPK Digital PCM Volume'" $1 >/dev/null 2>&1; amixer -c 0 cset "name='RCV Digital PCM Volume'" $2 >/dev/null 2>&1; }
amixer -c 0 cset "name='RCV Analog PCM Volume'" 0 >/dev/null 2>&1
amixer -c 0 cset "name='SPK Analog PCM Volume'" 0 >/dev/null 2>&1
case $CASE in
  both) setvol 817 817 ;;
  rcv) setvol 1 913 ;;
  spk) setvol 913 1 ;;
  silent) setvol 1 1 ;;
esac
amixer -c 0 cset "name='TERT_MI2S_RX Audio Mixer MultiMedia1'" 1 >/dev/null 2>&1
if [ "$CASE" != silent ]; then
  sleep 2
  aplay -D hw:0,0 -q /tmp/tone12.wav >/dev/null 2>&1
fi
sleep 1
amixer -c 0 cset "name='TERT_MI2S_RX Audio Mixer MultiMedia1'" 0 >/dev/null 2>&1
setvol 817 817
