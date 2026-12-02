#!/bin/sh
U=$(id -u user)
export XDG_RUNTIME_DIR=/run/user/$U
P="runuser -u user -- env XDG_RUNTIME_DIR=$XDG_RUNTIME_DIR"
echo "== procs"; ps -o pid,user,args | grep -E 'pulseaudio|pipewire|wireplumber' | grep -v grep | cut -c1-90
echo "== pulse socket"; ls -l $XDG_RUNTIME_DIR/pulse/ 2>&1
echo "== pactl server"; $P pactl info 2>&1 | grep -E 'Server Name|Server Version|Default Sink'
echo "== wpctl"; $P wpctl status 2>&1 | sed -n '1,40p'
echo "== units"; $P systemctl --user list-units --no-legend 'pipewire*' 'wireplumber*' 'pulseaudio*' 2>&1 | cut -c1-90
echo "== world"; grep -nE 'pulse|pipewire|wireplumber' /etc/apk/world
apk info -v 2>/dev/null | grep -E '^(pulseaudio|pipewire|wireplumber)-?[0-9]' 
