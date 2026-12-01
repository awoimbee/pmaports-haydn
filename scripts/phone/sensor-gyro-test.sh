#!/bin/sh
export XDG_RUNTIME_DIR=/run/user/10000
echo '=== accel raw'
timeout 10 ssccli --sensor accelerometer --timeout 6 2>&1 | tail -3
echo '=== gyro raw'
timeout 10 ssccli --sensor gyroscope --timeout 6 2>&1 | tail -6
echo '=== light'
timeout 10 ssccli --sensor light --timeout 6 2>&1 | tail -3
echo '=== monitor-sensor (claimed)'
timeout 8 runuser -u user -- env XDG_RUNTIME_DIR=$XDG_RUNTIME_DIR monitor-sensor 2>&1 | head -20
echo '=== orientation after claim'
runuser -u user -- env XDG_RUNTIME_DIR=$XDG_RUNTIME_DIR busctl call net.hadess.SensorProxy /net/hadess/SensorProxy net.hadess.SensorProxy ClaimAccelerometer 2>&1
sleep 2
runuser -u user -- env XDG_RUNTIME_DIR=$XDG_RUNTIME_DIR busctl get-property net.hadess.SensorProxy /net/hadess/SensorProxy net.hadess.SensorProxy AccelerometerOrientation 2>&1
echo '=== dmesg tail'
dmesg | tail -5
echo '=== slpi state'; cat /sys/class/remoteproc/remoteproc2/state
