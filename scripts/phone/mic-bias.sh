#!/bin/sh
id=$(id -u user)
for u in user greetd; do runuser -u $u -- env XDG_RUNTIME_DIR=/run/user/$(id -u $u) pactl suspend-source alsa_input.platform-sound.HiFi__Mic__source 1 2>/dev/null; done
D="/sys/kernel/debug/asoc/Xiaomi Mi 11i"
arecord -D hw:0,2 -f S16_LE -r 48000 -c 1 -d 3 /tmp/m.wav >/dev/null 2>&1 &
sleep 1.2
echo "== audio-codec (wcd938x) while recording"
for f in "$D"/audio-codec/dapm/*; do
	case "$(basename "$f")" in *BIAS*|*bias*) printf '%s\n' "$(head -1 "$f")";; esac
done
grep -h "" "$D/dapm/"* 2>/dev/null | grep -iE 'bias|DMIC' | head
wait
python3 -c "
import wave,struct; w=wave.open('/tmp/m.wav'); d=w.readframes(w.getnframes()); s=struct.unpack('<%dh'%(len(d)//2),d); print('peak',max(abs(x) for x in s))"
echo "== regulators"; for r in /sys/class/regulator/*; do n=$(cat $r/name 2>/dev/null); case $n in *bob*|*s10*|pm8350_s10) echo "$n $(cat $r/state 2>/dev/null) $(cat $r/microvolts 2>/dev/null)";; esac; done
for u in user greetd; do runuser -u $u -- env XDG_RUNTIME_DIR=/run/user/$(id -u $u) pactl suspend-source alsa_input.platform-sound.HiFi__Mic__source 0 2>/dev/null; done
