#!/bin/sh
pgrep -a -x pulseaudio
amixer -c 0 cset "name='VA DMIC MUX0'" DMIC3 >/dev/null
arecord -D hw:0,2 -f S16_LE -r 48000 -c 1 -d 1 /tmp/s3.wav 2>&1 | tail -2
amixer -c 0 cset "name='VA DMIC MUX0'" DMIC0 >/dev/null
arecord -D hw:0,2 -f S16_LE -r 48000 -c 1 -d 1 /tmp/s0.wav 2>&1 | tail -2
echo "== dmesg"; dmesg | tail -15
echo "== remoteproc"; for r in /sys/class/remoteproc/*; do echo "$(cat $r/name) $(cat $r/state)"; done
