#!/bin/sh
set -u
BASE=/usr/share/qcom/sm8350/xiaomi/haydn
systemctl stop hexagonrpcd-sdsp 2>/dev/null
sleep 1
echo '=== before'
find $BASE/sensors -maxdepth 1 2>&1
echo '=== install registry + sns_reg.conf'
tar xzf /tmp/sensfix.tar.gz -C $BASE
ls -l $BASE/sensors/
find $BASE/sensors/registry -type f | wc -l
echo '=== clear dmesg'
dmesg -C
echo '=== start service'
systemctl start hexagonrpcd-sdsp
sleep 12
systemctl status hexagonrpcd-sdsp --no-pager -l 2>&1 | head -14
echo '=== dmesg'
dmesg | tail -30
echo '=== slpi state'
cat /sys/class/remoteproc/remoteproc2/state 2>&1
echo '=== iio'
ls /sys/bus/iio/devices/ 2>&1
echo '=== sensor proxy'
busctl get-property net.hadess.SensorProxy /net/hadess/SensorProxy net.hadess.SensorProxy HasAccelerometer 2>&1
busctl get-property net.hadess.SensorProxy /net/hadess/SensorProxy net.hadess.SensorProxy HasGyroscope 2>&1
