#!/bin/sh
echo '=== hexagonrpcd log'
journalctl -u hexagonrpcd-sdsp -b --no-pager -o cat 2>&1 | tail -15
echo '=== slpi / fastrpc'
cat /sys/class/remoteproc/remoteproc2/state
pgrep -a hexagonrpcd
echo '=== iio devices'
ls -l /sys/bus/iio/devices/ 2>&1
for d in /sys/bus/iio/devices/*; do [ -e "$d/name" ] && echo "$d: $(cat $d/name)"; done 2>/dev/null
echo '=== iio-sensor-proxy'
systemctl status iio-sensor-proxy --no-pager -l 2>&1 | head -12
pgrep -a iio-sensor-proxy
echo '=== qrtr services'
ls /sys/bus/qrtr/devices/ 2>&1 | head
which qrtr-lookup && qrtr-lookup 2>&1 | head -20
echo '=== libssc tools'
ls /usr/bin/*ssc* /usr/libexec/*ssc* 2>&1
echo '=== sensor proxy props'
busctl introspect net.hadess.SensorProxy /net/hadess/SensorProxy 2>&1 | head -25
echo '=== dmesg sensor lines'
dmesg | grep -iE 'slpi|sensor|fastrpc|PDM' | tail -10
