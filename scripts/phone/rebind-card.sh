#!/bin/sh
echo '=== card device'
ls /sys/bus/platform/devices/ | grep -i -E '^sound|snd'
drv=/sys/bus/platform/drivers/snd-sm8250
ls $drv 2>/dev/null | head -5
echo
echo '=== bind the sound card again'
dev=$(ls /sys/bus/platform/devices/ | grep -x 'sound' | head -1)
echo "dev=$dev"
echo $dev > $drv/bind 2>&1 || echo 'bind failed'
sleep 4
echo
echo '=== cards'
cat /proc/asound/cards 2>&1
ls /sys/class/sound/ 2>&1
echo
echo '=== dmesg'
dmesg | tail -14
