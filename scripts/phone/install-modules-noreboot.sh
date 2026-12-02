#!/bin/sh
set -e
REL=7.3.0
rm -rf "/lib/modules/$REL"
mkdir -p "/lib/modules/$REL"
tar xzf /tmp/modules.tar.gz -C "/lib/modules/$REL"
depmod -a "$REL" 2>&1 | grep -v 'could not open modules' || true
echo '=== try load core modules'
for m in qcom_pm8008 i2c_qcom_cci qcom_camss imx355; do modprobe "$m" 2>&1 && echo "$m ok" || echo "$m FAIL"; done
echo '=== restart sensor/audio'
systemctl restart hexagonrpcd-sdsp 2>&1 || true
systemctl restart iio-sensor-proxy 2>&1 || true
echo '=== state'
lsmod | head
ls /dev/media* 2>&1
