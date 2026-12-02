#!/bin/sh
echo '=== 60-sensor.rules'
cat /usr/lib/udev/rules.d/60-sensor.rules
echo '=== 80-iio-sensor-proxy.rules'
cat /usr/lib/udev/rules.d/80-iio-sensor-proxy.rules
echo '=== journal mount/orientation'
journalctl -u iio-sensor-proxy -b --no-pager -o cat 2>/dev/null | grep -iE 'mount|orient|ssc|accel' | tail -30
echo '=== udev ssc devices'
udevadm info --export-db 2>/dev/null | grep -iE 'ssc|sensor' | head -20
