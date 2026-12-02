#!/bin/sh
export XDG_RUNTIME_DIR=/run/user/10000
export DBUS_SESSION_BUS_ADDRESS=unix:path=/run/user/10000/bus
echo '=== devices'
aplay -l 2>&1 | head -6
ls -l /dev/snd/pcmC0D0p
echo '=== stop servers'
runuser -u user -- env XDG_RUNTIME_DIR=$XDG_RUNTIME_DIR systemctl --user stop pipewire.socket pipewire.service wireplumber.service 2>&1 | tail -2
pkill -9 pulseaudio 2>/dev/null
sleep 2
pgrep -a 'pipewire|pulseaudio' | head -4
echo '=== aplay after stop'
dmesg -C
aplay -D hw:0,0 /tmp/t.wav 2>&1 | tail -3
echo '=== dmesg'
dmesg | tail -8
