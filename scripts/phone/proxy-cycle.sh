#!/bin/sh
echo '=== stop proxy'
systemctl stop iio-sensor-proxy
sleep 4
echo '=== start proxy'
systemctl start iio-sensor-proxy
sleep 12
echo '=== props'
sh /tmp/sensor-props.sh
echo '=== accel'
timeout 5 ssccli --sensor accelerometer --timeout 3 2>&1 | tail -1
