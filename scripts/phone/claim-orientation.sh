#!/bin/sh
echo '=== claim as root'
busctl call net.hadess.SensorProxy /net/hadess/SensorProxy net.hadess.SensorProxy ClaimAccelerometer 2>&1
sleep 2
echo '=== orientation'
busctl get-property net.hadess.SensorProxy /net/hadess/SensorProxy net.hadess.SensorProxy AccelerometerOrientation 2>&1
echo '=== accel now'
timeout 6 ssccli --sensor accelerometer --timeout 4 2>&1 | tail -2
