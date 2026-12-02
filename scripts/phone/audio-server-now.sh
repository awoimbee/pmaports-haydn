#!/bin/sh
echo '=== servers running'
pgrep -a pulseaudio | head -2
pgrep -a pipewire | head -2
pgrep -a wireplumber | head -2
echo '=== packages'
for p in pulseaudio pipewire pipewire-pulse wireplumber; do printf '%-14s ' $p; apk info -e $p >/dev/null 2>&1 && echo yes || echo no; done
echo '=== user units'
export XDG_RUNTIME_DIR=/run/user/10000
runuser -u user -- env XDG_RUNTIME_DIR=$XDG_RUNTIME_DIR systemctl --user is-active pipewire pipewire-pulse wireplumber pulseaudio 2>&1
echo '=== pactl'
runuser -u user -- env XDG_RUNTIME_DIR=$XDG_RUNTIME_DIR pactl info 2>&1 | head -4
runuser -u user -- env XDG_RUNTIME_DIR=$XDG_RUNTIME_DIR pactl list short cards 2>&1
runuser -u user -- env XDG_RUNTIME_DIR=$XDG_RUNTIME_DIR pactl list short sinks 2>&1
