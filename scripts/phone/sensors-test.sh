#!/bin/sh
echo '=== install hexagonrpcd stack'
apk add hexagonrpcd hexagonrpcd-systemd hexagonrpcd-udev iio-sensor-proxy 2>&1 | tail -3
echo
echo '=== install hexagonfs files'
mkdir -p /usr/share/qcom/sm8350/xiaomi/haydn
tar xzf /tmp/haydn-hexagonfs.tar.gz -C /usr/share/qcom/sm8350/xiaomi/haydn
find /usr/share/qcom/sm8350/xiaomi/haydn -maxdepth 2 -type d
install -Dm644 /tmp/hexagonrpcd.conf /usr/share/hexagonrpcd/hexagonrpcd-sdsp.conf
echo
echo '=== fastrpc devices'
ls -l /dev/fastrpc-* 2>&1
echo
echo '=== start hexagonrpcd-sdsp'
systemctl daemon-reload
systemctl enable --now hexagonrpcd-sdsp.service 2>&1 | tail -2
sleep 3
systemctl status hexagonrpcd-sdsp.service --no-pager 2>&1 | head -12
echo
echo '=== iio devices'
ls /sys/bus/iio/devices 2>&1
for d in /sys/bus/iio/devices/iio:device*; do [ -e "$d" ] && echo "$d: $(cat $d/name 2>/dev/null)"; done
echo
echo '=== journal'
journalctl -u hexagonrpcd-sdsp.service -n 20 --no-pager 2>&1 | tail -15
