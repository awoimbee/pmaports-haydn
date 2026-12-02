#!/bin/sh
# Throwaway PulseAudio as 'user' with its own runtime dir, verbose, to see why
# the UCM profile probe fails.  Does not touch the real session daemons.
D=/tmp/pa-probe; rm -rf $D; mkdir -p $D; chown user:user $D; chmod 700 $D
cat > $D/default.pa <<'PA'
load-module module-alsa-card device_id=0 use_ucm=yes tsched=yes
load-module module-null-sink
PA
chown user:user $D/default.pa
runuser -u user -- env XDG_RUNTIME_DIR=$D HOME=$D timeout 10 pulseaudio -n -F $D/default.pa --daemonize=no --exit-idle-time=-1 --use-pid-file=no --system=no -vvvv > $D/log 2>&1
grep -nE 'ucm|UCM|profile|Profile|Error|error|failed|Failed|open|mapping' $D/log | grep -viE 'module-null|dbus|bluez|systemd|cpu|memfd|shm' | head -60
