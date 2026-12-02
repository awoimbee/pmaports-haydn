#!/bin/sh
BASE=/usr/share/qcom/sm8350/xiaomi/haydn
echo '=== uptime'; cut -d' ' -f1 /proc/uptime
echo '=== svc'; systemctl is-active hexagonrpcd-sdsp; pgrep -a hexagonrpcd
echo '=== rpmsg ssc'; ls /sys/bus/rpmsg/devices/ | grep -i ipcrtr
echo '=== slpi'; cat /sys/class/remoteproc/remoteproc2/state
echo '=== log since start'; journalctl -u hexagonrpcd-sdsp -b --no-pager -o cat --since '-2 min' 2>&1 | tail -20
echo '=== dmesg'; dmesg | tail -10
echo '=== ssccli accel retry'
timeout 12 ssccli --sensor accelerometer --timeout 8 2>&1 | tail -15
echo '=== ssccli light retry'
timeout 12 ssccli --sensor light --timeout 8 2>&1 | tail -8
echo '=== proxy retry'
systemctl restart iio-sensor-proxy
sleep 3
busctl get-property net.hadess.SensorProxy /net/hadess/SensorProxy net.hadess.SensorProxy HasAccelerometer 2>&1
busctl get-property net.hadess.SensorProxy /net/hadess/SensorProxy net.hadess.SensorProxy AccelerometerOrientation 2>&1
