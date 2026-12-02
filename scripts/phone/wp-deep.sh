#!/bin/sh
export XDG_RUNTIME_DIR=/run/user/10000
export DBUS_SESSION_BUS_ADDRESS=unix:path=/run/user/10000/bus
echo '=== /dev/snd'
ls -l /dev/snd | head
command -v getfacl >/dev/null && getfacl /dev/snd/controlC0 /dev/snd/pcmC0D0p 2>&1 | head -20
echo '=== groups'
id user
echo '=== pipewire/wireplumber journal'
journalctl --user -n 60 --no-pager -o cat 2>&1 | grep -iE 'alsa|ucm|card|pipewire|wireplumber|error|fail' | tail -30
echo '=== service states'
runuser -u user -- env XDG_RUNTIME_DIR=$XDG_RUNTIME_DIR DBUS_SESSION_BUS_ADDRESS=$DBUS_SESSION_BUS_ADDRESS systemctl --user is-active pipewire wireplumber pipewire-pulse 2>&1
echo '=== spa alsa plugin'
ls /usr/lib/spa-0.2/alsa/ 2>&1
