#!/bin/sh
export XDG_RUNTIME_DIR=/run/user/10000
runuser -u user -- env XDG_RUNTIME_DIR=$XDG_RUNTIME_DIR pulseaudio -k 2>/dev/null
sleep 1
timeout 8 runuser -u user -- env XDG_RUNTIME_DIR=$XDG_RUNTIME_DIR strace -f -e trace=openat,newfstatat pulseaudio --daemonize=no -vv 2>&1 | grep -iE 'ucm2|alsa-card|working profile' | head -40
