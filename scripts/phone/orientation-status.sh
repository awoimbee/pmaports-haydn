#!/bin/sh
echo '=== iio-sensor-proxy'
systemctl is-active iio-sensor-proxy
journalctl -u iio-sensor-proxy -b --no-pager -o cat 2>/dev/null | tail -8
echo '=== props'
busctl get-property net.hadess.SensorProxy /net/hadess/SensorProxy net.hadess.SensorProxy HasAccelerometer 2>&1
busctl get-property net.hadess.SensorProxy /net/hadess/SensorProxy net.hadess.SensorProxy AccelerometerOrientation 2>&1
echo '=== ssc'
timeout 10 ssccli --sensor accelerometer --timeout 6 2>&1 | tail -2
echo '=== lsm6dso config placement'
grep -n -A40 '"\.placement"' /usr/share/qcom/sm8350/xiaomi/haydn/sensors/config/sm8350_lsm6dso_0.json | head -45
