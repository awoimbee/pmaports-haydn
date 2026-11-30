#!/bin/sh
set -x
systemctl stop hexagonrpcd-sdsp.service 2>/dev/null
apk del hexagonrpcd-systemd hexagonrpcd 2>&1 | tail -3
apk add --allow-untrusted /tmp/hexagonrpcd-0.3.2-r3.apk 2>&1 | tail -5
set +x
ls -l /usr/bin/hexagonrpcd
hexagonrpcd 2>&1 | head -8
echo '=== run 0.3.2 from a transient unit'
systemd-run --unit=hx-test --collect --property=User=fastrpc --property=Group=fastrpc \
  /usr/bin/hexagonrpcd -f /dev/fastrpc-sdsp -d sdsp -s -R /usr/share/qcom/sm8350/xiaomi/haydn/ 2>&1 | tail -3
sleep 6
journalctl -u hx-test -n 25 --no-pager 2>&1 | tail -20
echo '=== iio'
for d in /sys/bus/iio/devices/iio:device*; do [ -e "$d" ] && echo "$d: $(cat $d/name 2>/dev/null)"; done
