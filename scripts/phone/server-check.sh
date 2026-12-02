#!/bin/sh
echo '=== packages'
for p in pulseaudio pulseaudio-utils pipewire pipewire-pulse wireplumber pipewire-alsa; do
  printf '%-18s ' "$p"; apk info -e "$p" >/dev/null 2>&1 && echo yes || echo no
done
echo '=== user units'
export XDG_RUNTIME_DIR=/run/user/10000
export DBUS_SESSION_BUS_ADDRESS=unix:path=/run/user/10000/bus
runuser -u user -- env XDG_RUNTIME_DIR=$XDG_RUNTIME_DIR DBUS_SESSION_BUS_ADDRESS=$DBUS_SESSION_BUS_ADDRESS systemctl --user list-unit-files 'pulse*' 'pipewire*' 'wireplumber*' 2>&1 | head -15
echo '=== running'
runuser -u user -- env XDG_RUNTIME_DIR=$XDG_RUNTIME_DIR DBUS_SESSION_BUS_ADDRESS=$DBUS_SESSION_BUS_ADDRESS systemctl --user is-active pulseaudio pipewire pipewire-pulse wireplumber 2>&1
pgrep -a pulseaudio | head -3
pgrep -a pipewire | head -3
echo '=== pactl info (uid 10000)'
runuser -u user -- env XDG_RUNTIME_DIR=$XDG_RUNTIME_DIR DBUS_SESSION_BUS_ADDRESS=$DBUS_SESSION_BUS_ADDRESS PULSE_SERVER=unix:/run/user/10000/pulse/native pactl info 2>&1 | head -8
echo '=== pactl cards'
runuser -u user -- env XDG_RUNTIME_DIR=$XDG_RUNTIME_DIR DBUS_SESSION_BUS_ADDRESS=$DBUS_SESSION_BUS_ADDRESS PULSE_SERVER=unix:/run/user/10000/pulse/native pactl list short cards 2>&1
ls -l /run/user/10000/pulse/ 2>&1 | head -5
