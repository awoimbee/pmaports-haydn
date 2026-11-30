#!/bin/sh
echo '=== vendor/dsp'
ls -l /mnt/vendor/dsp 2>&1
echo '=== vendor/dsp/sdsp'
ls -l /mnt/vendor/dsp/sdsp 2>&1
echo '=== copy sdsp files'
mkdir -p /usr/share/qcom/sm8350/xiaomi/haydn/dsp/sdsp
cp -a /mnt/vendor/dsp/sdsp/. /usr/share/qcom/sm8350/xiaomi/haydn/dsp/sdsp/ 2>&1
ls -l /usr/share/qcom/sm8350/xiaomi/haydn/dsp/sdsp | head -20
echo '=== unmount + cleanup'
umount /mnt/vendor 2>&1
rm -rf /tmp/vendorparts
echo '=== restart service'
systemctl restart hexagonrpcd-sdsp.service
sleep 5
systemctl is-active hexagonrpcd-sdsp.service
journalctl -u hexagonrpcd-sdsp.service -n 25 --no-pager 2>&1 | tail -20
echo '=== iio'
for d in /sys/bus/iio/devices/iio:device*; do [ -e "$d" ] && echo "$d: $(cat $d/name 2>/dev/null)"; done
