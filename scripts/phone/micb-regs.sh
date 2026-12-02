#!/bin/sh
for u in user greetd; do runuser -u $u -- env XDG_RUNTIME_DIR=/run/user/$(id -u $u) pactl suspend-source alsa_input.platform-sound.HiFi__Mic__source 1 2>/dev/null; done
R=$(ls -d /sys/kernel/debug/regmap/*audio-codec* /sys/kernel/debug/regmap/*wcd938x* 2>/dev/null | head -3)
echo "regmaps: $R"
ls /sys/kernel/debug/regmap/ | grep -iE 'sdw|wcd|codec' | head
rd() { for m in /sys/kernel/debug/regmap/*; do f=$m/registers; [ -r $f ] || continue; grep -q "^3022:" $f 2>/dev/null && { echo "-- $(basename $m)"; grep -E "^30(12|13|14|15|16|22|23|24|25|26|71|72):" $f; }; done; }
echo "== idle"; rd
arecord -D hw:0,2 -f S16_LE -r 48000 -c 1 -d 3 /tmp/m.wav >/dev/null 2>&1 &
sleep 1.5
echo "== recording"; rd
wait
for u in user greetd; do runuser -u $u -- env XDG_RUNTIME_DIR=/run/user/$(id -u $u) pactl suspend-source alsa_input.platform-sound.HiFi__Mic__source 0 2>/dev/null; done
