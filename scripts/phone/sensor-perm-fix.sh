#!/bin/sh
BASE=/usr/share/qcom/sm8350/xiaomi/haydn
echo '=== stop service'
systemctl stop hexagonrpcd-sdsp
sleep 2
echo '=== perms before'
ls -l $BASE/sensors/ | head
ls -l $BASE/sensors/registry/registry/ | head -4
echo '=== fix perms'
chown -R root:fastrpc $BASE/sensors
chmod -R a+rX $BASE/sensors
ls -l $BASE/sensors/registry/registry/sns_oem13.Light $BASE/sensors/sns_reg.conf
echo '=== clear dmesg'
dmesg -C
echo '=== start'
systemctl start hexagonrpcd-sdsp
sleep 15
systemctl status hexagonrpcd-sdsp --no-pager -l 2>&1 | head -12
echo '=== dmesg'
dmesg | tail -20
echo '=== slpi'
cat /sys/class/remoteproc/remoteproc2/state
echo '=== log'
journalctl -u hexagonrpcd-sdsp -b --no-pager -o cat 2>&1 | tail -8
echo '=== ssccli accel 8s'
timeout 10 ssccli --sensor accelerometer --timeout 6 2>&1 | tail -12
echo '=== proxy'
systemctl restart iio-sensor-proxy
sleep 3
busctl get-property net.hadess.SensorProxy /net/hadess/SensorProxy net.hadess.SensorProxy HasAccelerometer 2>&1
busctl get-property net.hadess.SensorProxy /net/hadess/SensorProxy net.hadess.SensorProxy AccelerometerOrientation 2>&1
echo '=== iio'
ls /sys/bus/iio/devices/
