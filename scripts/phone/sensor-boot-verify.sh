#!/bin/sh
echo '=== uptime'; cut -d' ' -f1 /proc/uptime
echo '=== service'; systemctl is-active hexagonrpcd-sdsp; systemctl is-enabled hexagonrpcd-sdsp
echo '=== slpi'; cat /sys/class/remoteproc/remoteproc2/state
echo '=== dmesg sensor'; dmesg | grep -iE 'sensor_process|sns_registry|crash detected' | tail -6
echo '=== accelerometer'; timeout 8 ssccli --sensor accelerometer --timeout 5 2>&1 | tail -3
echo '=== gyroscope'; timeout 8 ssccli --sensor gyroscope --timeout 5 2>&1 | tail -3
echo '=== light'; timeout 8 ssccli --sensor light --timeout 5 2>&1 | tail -2
echo '=== iio-sensor-proxy'; systemctl is-active iio-sensor-proxy
for p in HasAccelerometer HasAmbientLight; do printf '%s: ' $p; busctl get-property net.hadess.SensorProxy /net/hadess/SensorProxy net.hadess.SensorProxy $p 2>&1; done
echo '=== audio card/sink'
export XDG_RUNTIME_DIR=/run/user/10000
runuser -u user -- env XDG_RUNTIME_DIR=$XDG_RUNTIME_DIR pactl list short cards 2>&1 | head -3
runuser -u user -- env XDG_RUNTIME_DIR=$XDG_RUNTIME_DIR pactl list short sinks 2>&1 | head -3
