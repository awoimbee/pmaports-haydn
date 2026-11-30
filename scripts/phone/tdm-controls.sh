#!/bin/sh
echo '=== pcm devices'
aplay -l 2>&1 | head -20
echo
echo '=== TERT controls'
amixer -c 0 controls 2>/dev/null | grep -i 'TERT' | head -20
echo
echo '=== dmesg sound errors'
dmesg | grep -iE 'asoc|sm8250|tdm|cs35l41' | tail -20
