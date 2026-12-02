#!/bin/sh
export XDG_RUNTIME_DIR=/run/user/10000
export PULSE_SERVER=unix:/run/user/10000/pulse/native
echo '=== installed ucm'
ls -l /usr/share/alsa/ucm2/conf.d/sm8250/ /usr/share/alsa/ucm2/Xiaomi/Mi11i/ 2>&1
echo '=== ucm package'
apk info -e alsa-ucm-conf-xiaomi-haydn 2>&1
echo '=== cards/sinks'
runuser -u user -- env XDG_RUNTIME_DIR=$XDG_RUNTIME_DIR PULSE_SERVER=$PULSE_SERVER pactl list short cards 2>&1
runuser -u user -- env XDG_RUNTIME_DIR=$XDG_RUNTIME_DIR PULSE_SERVER=$PULSE_SERVER pactl list short sinks 2>&1
runuser -u user -- env XDG_RUNTIME_DIR=$XDG_RUNTIME_DIR PULSE_SERVER=$PULSE_SERVER pactl list short sources 2>&1
echo '=== profile'
runuser -u user -- env XDG_RUNTIME_DIR=$XDG_RUNTIME_DIR PULSE_SERVER=$PULSE_SERVER pactl list cards 2>&1 | grep -E 'Name:|Active Profile|HiFi|sinks:' | head -12
echo '=== installed hifi diff vs local test'
diff -u /usr/share/alsa/ucm2/Xiaomi/Mi11i/HiFi.conf /tmp/HiFi-test.conf 2>&1 | head -20
