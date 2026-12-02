#!/bin/sh
echo '=== dev numbers'
cat /sys/class/sound/pcmC0D0p/dev
ls -l /dev/snd/pcmC0D0p
echo '=== boot dmesg audio'
dmesg | grep -iE 'audio|avs|pas|pqm|q6|apr|adsp' | head -40
echo '=== adsp pd'
ls /sys/bus/apr/devices/ 2>/dev/null | head
cat /sys/class/remoteproc/remoteproc0/firmware 2>/dev/null
