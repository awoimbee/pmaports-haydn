#!/bin/sh
for u in user greetd; do runuser -u $u -- env XDG_RUNTIME_DIR=/run/user/$(id -u $u) sh -c 'pactl suspend-source alsa_input.platform-sound.HiFi__Mic__source 1; pactl suspend-sink alsa_output.platform-sound.HiFi__Speaker__sink 1' 2>/dev/null; done
P=$(ls -d /sys/kernel/debug/pinctrl/*33c0000* 2>/dev/null | head -1)
echo "pinctrl dir: $P"
echo "== pinmux-pins (idle)"; grep -E '^pin (0|1|2|5|6|7|8|9|12|13|14) ' $P/pinmux-pins
echo "== pinctrl-handles"; grep -B1 -A3 -iE 'dmic' $P/pinctrl-handles 2>/dev/null | head -30
arecord -D hw:0,2 -f S16_LE -r 48000 -c 1 -d 3 /tmp/m.wav >/dev/null 2>&1 &
sleep 1.2
echo "== pinmux-pins (recording)"; grep -E '^pin (6|7) ' $P/pinmux-pins
echo "== pinconf (recording)"; grep -E '^pin (6|7) ' $P/pinconf-pins 2>/dev/null
wait
echo "== VA_DEC0 Volume 84"
amixer -c 0 cset "name='VA_DEC0 Volume'" 84 >/dev/null
arecord -D hw:0,2 -f S16_LE -r 48000 -c 1 -d 3 /tmp/v.wav >/dev/null 2>&1
python3 -c "
import wave,struct,math; w=wave.open('/tmp/v.wav'); sr=w.getframerate(); d=w.readframes(w.getnframes()); s=struct.unpack('<%dh'%(len(d)//2),d)[int(0.6*sr):]
print('rms %.1f zeros %.1f%%' % (math.sqrt(sum(x*x for x in s)/len(s)), 100.0*sum(1 for x in s if x==0)/len(s)))"
for u in user greetd; do runuser -u $u -- env XDG_RUNTIME_DIR=/run/user/$(id -u $u) sh -c 'pactl suspend-source alsa_input.platform-sound.HiFi__Mic__source 0; pactl suspend-sink alsa_output.platform-sound.HiFi__Speaker__sink 0' 2>/dev/null; done
