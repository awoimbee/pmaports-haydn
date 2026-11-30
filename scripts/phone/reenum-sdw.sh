#!/bin/sh
drv=/sys/bus/platform/drivers/qcom-soundwire
echo '=== before'
for s in /sys/bus/soundwire/devices/sdw:*; do echo "$(basename $s): $(cat $s/status)"; done
echo
echo '=== re-enumerate the RX master (3210000.soundwire)'
echo 3210000.soundwire > $drv/unbind 2>&1 || echo 'unbind failed'
sleep 1
echo 3210000.soundwire > $drv/bind 2>&1 || echo 'bind failed'
sleep 3
echo
echo '=== after'
for s in /sys/bus/soundwire/devices/sdw:*; do echo "$(basename $s): $(cat $s/status)"; done
echo
echo '=== dmesg'
dmesg | tail -12
