#!/bin/sh
echo '=== iio-sensor-proxy package files'
apk info -L iio-sensor-proxy 2>/dev/null | head -20
echo '=== binary link'
BIN=$(command -v iio-sensor-proxy || echo /usr/libexec/iio-sensor-proxy)
echo "bin=$BIN"
ldd "$BIN" 2>/dev/null | grep -iE 'ssc|sensor'
echo '=== strings mount/orientation'
strings "$BIN" 2>/dev/null | grep -iE 'mount|orientation|ssc|matrix' | head -30
echo '=== udev rules'
grep -rilE 'accel|mount' /usr/lib/udev/rules.d /etc/udev/rules.d 2>/dev/null | head
echo '=== libssc'
ls -l /usr/lib/libssc* 2>&1
echo '=== ssccli version'
ssccli --help 2>&1 | head -20
echo '=== current accel'
timeout 6 ssccli --sensor accelerometer --timeout 4 2>&1 | tail -3
echo '=== current gyro'
timeout 6 ssccli --sensor gyroscope --timeout 4 2>&1 | tail -3
