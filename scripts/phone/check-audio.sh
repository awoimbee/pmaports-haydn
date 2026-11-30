#!/bin/sh
echo '=== soundwire / codec / card'
dmesg | grep -i -E 'soundwire|wcd938|snd-sm8250|asoc|sound card' | tail -20
echo
echo '=== cards'
cat /proc/asound/cards 2>&1
ls /sys/class/sound/ 2>&1
echo
echo '=== pcm / dai'
ls /dev/snd 2>&1
cat /proc/asound/pcm 2>&1 | head -12
echo
echo '=== component list'
ls /sys/kernel/debug/asoc/components 2>/dev/null | head -20
echo
echo '=== errors'
dmesg | grep -i -E 'error|fail' | grep -v -i 'btf\|verif\|uevent\|Restrict\|battmgr\|time_to_full' | tail -10
