#!/bin/sh
echo '=== rpmsg devices'
ls /sys/bus/rpmsg/devices/ 2>&1
echo '=== aux drivers bound?'
for a in /sys/bus/auxiliary/devices/*; do
  if [ -e "$a/driver" ]; then echo "$a BOUND $(basename $(readlink $a/driver))"; else echo "$a UNBOUND"; fi
done
echo '=== dmesg tail for battles'
dmesg | grep -i -E 'bat|charg|ucsi|rpmsg|pmic_glink|glink' | tail -25
echo '=== deferred'
cat /sys/kernel/debug/devices_deferred 2>&1
echo '=== power supply'
ls /sys/class/power_supply/ 2>&1
echo '=== battmgr dir'
ls /sys/bus/auxiliary/devices/pmic_glink.power-supply.0/ 2>&1
