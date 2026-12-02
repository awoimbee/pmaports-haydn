#!/bin/sh
export XDG_RUNTIME_DIR=/run/user/10000
echo '=== orientation lock'
runuser -u user -- env XDG_RUNTIME_DIR=$XDG_RUNTIME_DIR gsettings get org.gnome.settings-daemon.peripherals.touchscreen orientation-lock 2>&1
echo '=== sensors proxy props'
for p in HasAccelerometer AccelerometerOrientation; do printf '%s: ' $p; busctl get-property net.hadess.SensorProxy /net/hadess/SensorProxy net.hadess.SensorProxy $p 2>&1; done
echo '=== accel'
timeout 6 ssccli --sensor accelerometer --timeout 4 2>&1 | tail -2
