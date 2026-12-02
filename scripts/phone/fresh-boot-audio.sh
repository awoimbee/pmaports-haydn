#!/bin/sh
echo '=== uptime'; cat /proc/uptime
echo '=== apr before'; ls /sys/bus/apr/devices/ 2>&1 | head -8
echo '=== adsp log'; dmesg | grep -iE 'adsp|apr|q6|avs|protection|crash|remoteproc' | head -30
echo '=== aplay'; aplay -D hw:0,0 /tmp/t.wav 2>&1 | tail -2
echo '=== apr after'; ls /sys/bus/apr/devices/ 2>&1 | head -8
echo '=== dmesg after'; dmesg | tail -8
