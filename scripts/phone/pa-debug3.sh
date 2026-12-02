#!/bin/sh
echo '=== alsaucm set verb'
alsaucm -c hw:0 set _verb HiFi 2>&1 | head -8
echo '=== list devices'
alsaucm -c hw:0 list devices 2>&1 | head -10
echo '=== pa root debug'
rm -rf /tmp/parun && mkdir -p /tmp/parun
XDG_RUNTIME_DIR=/tmp/parun timeout 8 pulseaudio --daemonize=no -vv --exit-idle-time=-1 > /tmp/pa_root2.log 2>&1 &
sleep 6
grep -iE 'ucm|profile|Error opening PCM|working profile|Failed' /tmp/pa_root2.log | tail -25
