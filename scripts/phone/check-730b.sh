#!/bin/sh
echo '=== phosh / session'
ps ax 2>/dev/null | grep -c '[p]hosh'
ls /run/user/1000/wayland-0 2>/dev/null && echo 'wayland socket present'
echo
echo '=== wifi scan'
ip link show wlan0 | head -2
iw dev wlan0 scan 2>/dev/null | grep -E 'SSID:|signal:|DS Parameter set: channel' | head -12
echo
echo '=== flash torch (1 s at full brightness)'
d=/sys/class/leds/white:flash-0
echo 255 > "$d/brightness"; echo "on: $(cat $d/brightness)"; sleep 1
echo 0 > "$d/brightness"; echo "off: $(cat $d/brightness)"
echo "flash_fault: '$(cat $d/flash_fault 2>/dev/null)'"
echo
echo '=== capture 2 s from the mic (hw:0,1)'
timeout 5 arecord -D hw:0,1 -f S16_LE -r 48000 -c 1 -d 2 /tmp/mic.wav 2>&1 | tail -3
ls -l /tmp/mic.wav 2>/dev/null
python3 - <<'PY'
import wave, struct, sys
try:
    w = wave.open('/tmp/mic.wav')
    n = w.getnframes(); d = w.readframes(min(n, 48000))
    v = struct.unpack('<%dh' % (len(d)//2), d)
    print('frames', n, 'peak', max(abs(x) for x in v) if v else 0)
except Exception as e:
    print('no wav:', e)
PY
echo
echo '=== touch input events (name + abs ranges)'
for d in /sys/class/input/input*; do
  n=$(cat "$d/name" 2>/dev/null)
  case "$n" in *FocalTech*|*fts*) echo "$n"; cat "$d/capabilities/abs" 2>/dev/null | head -2;; esac
done
