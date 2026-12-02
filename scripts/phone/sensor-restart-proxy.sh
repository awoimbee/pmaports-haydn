#!/bin/sh
echo '=== restart iio-sensor-proxy'
systemctl restart iio-sensor-proxy
sleep 4
systemctl status iio-sensor-proxy --no-pager -l 2>&1 | head -10
echo '=== props'
for p in HasAccelerometer HasAmbientLight HasProximity AccelerometerOrientation; do
  printf '%s: ' "$p"
  busctl get-property net.hadess.SensorProxy /net/hadess/SensorProxy net.hadess.SensorProxy "$p" 2>&1
done
echo '=== iio'
ls /sys/bus/iio/devices/ 2>&1
echo '=== proxy log'
journalctl -u iio-sensor-proxy -b --no-pager -o cat 2>&1 | tail -20
echo '=== ssccli accel short'
timeout 15 ssccli --sensor accelerometer --timeout 10 2>&1 | tail -20
echo '=== ssccli light short'
timeout 15 ssccli --sensor light --timeout 10 2>&1 | tail -10
echo '=== hexagonrpcd state'
systemctl is-active hexagonrpcd-sdsp
echo '=== dmesg'
dmesg | tail -8
