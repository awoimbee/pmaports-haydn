#!/bin/sh
echo '=== sysfs buses with q'
ls /sys/bus | grep -i -E 'qrtr|smd|rpmsg|glink'
echo '=== smd channels'
ls /sys/bus/smd/devices 2>&1 | head
ls /sys/class/smd 2>&1 | head
echo '=== glink'
ls /sys/bus/rpmsg/devices 2>&1 | head -20
echo '=== dmesg qrtr/smd/glink'
dmesg | grep -iE 'qrtr|smd|glink|ipcrtr' | head -20
echo '=== dt ipcrtr'
find /sys/firmware/devicetree -iname '*ipcrtr*' 2>/dev/null | head
find /proc/device-tree -iname '*ipcrtr*' 2>/dev/null | head
echo '=== remoteproc namespaces'
for r in /sys/class/remoteproc/*; do echo "$r $(cat $r/name)"; ls $r | grep -i rpmsg; done
echo '=== ssccli accel'
timeout 12 ssccli --sensor accelerometer --timeout 8 -v 2>&1 | tail -25
echo '=== ssccli gyro'
timeout 12 ssccli --sensor gyroscope --timeout 8 -v 2>&1 | tail -15
