#!/bin/sh
echo '=== kernel'; uname -r
echo '=== camss/cci/pm8008/imx355 in dmesg'
dmesg | grep -iE 'camss|cci|pm8008|imx355|csiphy|csid|vfe|titan' | tail -50
echo '=== modules'
lsmod | grep -iE 'camss|cci|pm8008|imx355|videodev|media'
echo '=== media devices'
ls -l /dev/media* /dev/video* 2>&1
echo '=== platform devices'
ls /sys/bus/platform/devices/ | grep -iE 'camss|cci|pm8008'
echo '=== i2c adapters'
i2cdetect -l 2>&1 | grep -i cci
echo '=== cci bus scan'
for n in $(i2cdetect -l 2>/dev/null | awk '/CCI/ {sub("i2c-","",$1); print $1}'); do
  echo "--- i2c-$n"
  i2cdetect -y "$n" 2>&1 | tail -9
done
echo '=== pm8008 regulators'
ls /sys/class/regulator/ | wc -l
grep -l 'pm8008' /sys/class/regulator/*/name 2>/dev/null | while read f; do printf '%s = ' "$f"; cat "$f"; done
echo '=== media-ctl topology'
media-ctl -p 2>&1 | head -60
