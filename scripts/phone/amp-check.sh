#!/bin/sh
id=$(id -u user)
P="runuser -u user -- env XDG_RUNTIME_DIR=/run/user/$id"
python3 - <<'PY'
import struct, math, wave
sr=48000; fr=bytearray()
for i in range(int(sr*4)):
    v=int(16000*math.sin(2*math.pi*660*i/sr)); fr+=struct.pack('<hh',v,v)
w=wave.open('/tmp/beep4.wav','wb'); w.setnchannels(2); w.setsampwidth(2); w.setframerate(sr); w.writeframes(bytes(fr)); w.close()
PY
chmod 644 /tmp/beep4.wav
$P paplay /tmp/beep4.wav &
sleep 1.5
for a in 1-0040 1-0041; do
	printf '%s PWR_CTRL1=%s SP_ENABLES=%s\n' $a "$(grep -E '^0*2014:' /sys/kernel/debug/regmap/$a/registers | cut -d' ' -f2)" "$(grep -E '^0*4800:' /sys/kernel/debug/regmap/$a/registers | cut -d' ' -f2)"
done
wait
echo "up $(cut -d' ' -f1 /proc/uptime)s"
