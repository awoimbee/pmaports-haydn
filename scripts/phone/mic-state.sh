#!/bin/sh
id=$(id -u user)
P="runuser -u user -- env XDG_RUNTIME_DIR=/run/user/$id"
r() { for c in "MultiMedia3 Mixer VA_CODEC_DMA_TX_0" "VA DEC0 MUX" "VA DMIC MUX0" "VA_AIF1_CAP Mixer DEC0" "VA_DEC0 Volume"; do printf '  %-38s %s\n' "$c" "$(amixer -c 0 cget "name='$c'" | sed -n 's/.*: values=//p')"; done; }
echo "== idle"; r
$P sh -c 'parecord --channels=1 --rate=48000 --format=s16le --file-format=wav /tmp/m.wav & echo $! > /tmp/m.pid'
sleep 1.5
echo "== recording"; r
echo "source state: $($P pactl list short sources | grep Mic)"
echo "port: $($P pactl list sources | grep -E 'Active Port' | head -2)"
kill $(cat /tmp/m.pid); sleep 0.3
echo "== ucm device enable? (alsaucm cannot see PA's manager; check codec dapm instead)"
grep -E 'VA DMIC0|VA DEC0|VA_AIF1 CAP|VA SWR' /sys/kernel/debug/asoc/*/3370000.codec/dapm/* 2>/dev/null | head -0
ls "/sys/kernel/debug/asoc/Xiaomi Mi 11i/3370000.codec/dapm/" 2>/dev/null | grep -iE 'dmic|dec0|aif1' | head
