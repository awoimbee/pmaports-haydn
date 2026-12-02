#!/bin/sh
id=$(id -u user)
P="runuser -u user -- env XDG_RUNTIME_DIR=/run/user/$id"
G="runuser -u greetd -- env XDG_RUNTIME_DIR=/run/user/$(id -u greetd)"
for p in "$P" "$G"; do $p pactl suspend-source alsa_input.platform-sound.HiFi__Mic__source 1 2>/dev/null; done
echo "== boot log"; dmesg | grep -iE 'wcd938x|soundwire|swr|va.macro|va_macro|lpass-va|micb|dmic' | head -15
D="/sys/kernel/debug/asoc/Xiaomi Mi 11i"
ls "$D" | head -30
arecord -D hw:0,2 -f S16_LE -r 48000 -c 1 -d 3 /tmp/m.wav >/dev/null 2>&1 &
sleep 1.2
echo "== dapm while recording"
for f in "$D"/*/dapm/* ; do
	case "$(basename "$f")" in *MIC*BIAS*|*DMIC0*|*"VA DEC0"*|*"VA_AIF1"*|*"VA DMIC"*|*bias_level*) printf '%s: %s\n' "${f#$D/}" "$(head -1 "$f")";; esac
done 2>/dev/null | head -20
wait
for p in "$P" "$G"; do $p pactl suspend-source alsa_input.platform-sound.HiFi__Mic__source 0 2>/dev/null; done
