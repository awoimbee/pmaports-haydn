#!/bin/sh
BASE=/usr/share/qcom/sm8350/xiaomi/haydn
systemctl stop hexagonrpcd-sdsp 2>/dev/null
echo '=== soc0 contents'
ls /sys/devices/soc0/
echo '=== build socinfo'
rm -rf $BASE/socinfo
mkdir -p $BASE/socinfo
for f in family machine hw_platform platform_subtype platform_subtype_id platform_version soc_id revision serial_number; do
  if [ -e /sys/devices/soc0/$f ]; then cp /sys/devices/soc0/$f $BASE/socinfo/$f; fi
done
ls -l $BASE/socinfo/
cat $BASE/socinfo/soc_id $BASE/socinfo/hw_platform 2>/dev/null
chown -R root:fastrpc $BASE/socinfo
chmod -R a+rX $BASE/socinfo
echo '=== clear dmesg'
dmesg -C
echo '=== start'
systemctl start hexagonrpcd-sdsp
sleep 20
systemctl status hexagonrpcd-sdsp --no-pager -l 2>&1 | head -8
echo '=== log'
journalctl -u hexagonrpcd-sdsp -b --no-pager -o cat --since '-1 min' 2>&1 | tail -15
echo '=== dmesg'
dmesg | tail -15
echo '=== slpi'; cat /sys/class/remoteproc/remoteproc2/state
echo '=== ssccli accel'
timeout 12 ssccli --sensor accelerometer --timeout 8 2>&1 | tail -6
echo '=== proxy'
systemctl restart iio-sensor-proxy
sleep 3
for p in HasAccelerometer HasAmbientLight HasProximity; do printf '%s: ' $p; busctl get-property net.hadess.SensorProxy /net/hadess/SensorProxy net.hadess.SensorProxy $p; done
busctl get-property net.hadess.SensorProxy /net/hadess/SensorProxy net.hadess.SensorProxy AccelerometerOrientation
