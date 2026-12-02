#!/bin/sh
for p in HasAccelerometer AccelerometerOrientation; do
  printf '%s: ' "$p"
  busctl get-property net.hadess.SensorProxy /net/hadess/SensorProxy net.hadess.SensorProxy "$p" 2>&1
done
