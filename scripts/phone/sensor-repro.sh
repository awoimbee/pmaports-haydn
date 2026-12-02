#!/bin/sh
echo '=== version'
apk info -v hexagonrpcd 2>&1
hexagonrpcd --help 2>&1 | head -30
echo '=== unit'
cat /usr/lib/systemd/system/hexagonrpcd-sdsp.service 2>&1
echo '=== dropin'
cat /etc/systemd/system/hexagonrpcd-sdsp.service.d/10-fw-dir.conf 2>&1
echo '=== dsp/sdsp tree'
find /usr/share/qcom/sm8350/xiaomi/haydn/dsp -maxdepth 3 2>&1 | head -30
du -sh /usr/share/qcom/sm8350/xiaomi/haydn/* 2>&1
echo '=== run foreground'
systemctl start hexagonrpcd-sdsp 2>&1
sleep 6
systemctl status hexagonrpcd-sdsp --no-pager -l 2>&1 | tail -20
echo '=== dmesg tail'
dmesg | tail -25
echo '=== slpi state'
cat /sys/class/remoteproc/remoteproc2/state 2>&1
echo '=== iio'
ls /sys/bus/iio/devices/ 2>&1
