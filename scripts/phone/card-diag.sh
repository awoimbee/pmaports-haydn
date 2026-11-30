#!/bin/sh
dmesg | grep -iE 'asoc|snd|sm8250|macro|codec|sound' | tail -40
echo '=== cards'
cat /proc/asound/cards
echo '=== components'
cat /sys/kernel/debug/asoc/components 2>/dev/null
