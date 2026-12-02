#!/bin/sh
echo '=== units'
systemctl status hexagonrpcd-sdsp --no-pager -l 2>&1 | head -15
systemctl is-enabled hexagonrpcd-sdsp 2>&1
echo '=== config'
cat /usr/share/hexagonrpcd/hexagonrpcd-sdsp.conf 2>&1
echo '=== hexagonfs'
ls /usr/share/qcom/sm8350/xiaomi/haydn/ 2>&1
find /usr/share/qcom/sm8350/xiaomi/haydn -maxdepth 3 2>/dev/null | head -20
echo '=== fastrpc'
ls -l /dev/fastrpc* 2>&1
echo '=== iio'
ls /sys/bus/iio/devices/ 2>&1
echo '=== slpi state'
cat /sys/class/remoteproc/remoteproc2/state 2>&1
echo '=== packages'
for p in hexagonrpcd hexagonrpcd-systemd hexagonrpcd-udev iio-sensor-proxy libssc; do printf '%-22s ' $p; apk info -e $p >/dev/null 2>&1 && echo yes || echo no; done
