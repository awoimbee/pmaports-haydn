#!/bin/sh
BASE=/usr/share/qcom/sm8350/xiaomi/haydn
systemctl stop hexagonrpcd-sdsp 2>/dev/null
sleep 1
echo '=== write socinfo props'
printf 'MTP' > $BASE/socinfo/hw_platform
printf '0' > $BASE/socinfo/platform_subtype
printf '0' > $BASE/socinfo/platform_subtype_id
printf '0' > $BASE/socinfo/platform_version
chown -R root:fastrpc $BASE/socinfo
chmod -R a+rX $BASE/socinfo
ls -l $BASE/socinfo/
dmesg -C
systemctl start hexagonrpcd-sdsp
sleep 20
echo '=== svc'; systemctl is-active hexagonrpcd-sdsp
echo '=== log'
journalctl -u hexagonrpcd-sdsp -b --no-pager -o cat --since '-1 min' 2>&1 | tail -12
echo '=== dmesg'; dmesg | tail -12
echo '=== slpi'; cat /sys/class/remoteproc/remoteproc2/state
echo '=== ssccli accel'
timeout 12 ssccli --sensor accelerometer --timeout 8 2>&1 | tail -8
echo '=== proxy'
systemctl restart iio-sensor-proxy
sleep 4
for p in HasAccelerometer HasAmbientLight HasProximity; do printf '%s: ' $p; busctl get-property net.hadess.SensorProxy /net/hadess/SensorProxy net.hadess.SensorProxy $p; done
busctl get-property net.hadess.SensorProxy /net/hadess/SensorProxy net.hadess.SensorProxy AccelerometerOrientation
