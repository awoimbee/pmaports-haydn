#!/bin/sh
export XDG_RUNTIME_DIR=/run/user/10000
export PULSE_SERVER=unix:/run/user/10000/pulse/native
install -m644 /tmp/HiFi.conf /usr/share/alsa/ucm2/Xiaomi/Mi11i/HiFi.conf
python3 - <<'PY'
import struct, math, wave
sr=48000; n=sr*2
fr=bytearray()
for i in range(n):
    v=int(30000*math.sin(2*math.pi*440*i/sr)); fr+=struct.pack('<hh',v,v)
w=wave.open('/tmp/t.wav','wb'); w.setnchannels(2); w.setsampwidth(2); w.setframerate(sr); w.writeframes(bytes(fr)); w.close()
PY
echo '=== raw with route'
aplay -D hw:0,0 /tmp/t.wav 2>&1 | tail -1
echo '=== reload pa'
runuser -u user -- env XDG_RUNTIME_DIR=$XDG_RUNTIME_DIR PULSE_SERVER=$PULSE_SERVER pactl unload-module module-udev-detect >/dev/null 2>&1
sleep 1
runuser -u user -- env XDG_RUNTIME_DIR=$XDG_RUNTIME_DIR PULSE_SERVER=$PULSE_SERVER pactl load-module module-udev-detect >/dev/null 2>&1
sleep 3
runuser -u user -- env XDG_RUNTIME_DIR=$XDG_RUNTIME_DIR PULSE_SERVER=$PULSE_SERVER pactl list short cards 2>&1
runuser -u user -- env XDG_RUNTIME_DIR=$XDG_RUNTIME_DIR PULSE_SERVER=$PULSE_SERVER pactl list short sinks 2>&1
echo '=== journal'
journalctl -b _UID=10000 --no-pager -o cat 2>&1 | grep -iE 'module-alsa-card|working profile|Error opening PCM|Found UCM' | tail -5
