#!/bin/sh
systemctl stop hexagonrpcd-sdsp.service 2>/dev/null
/usr/bin/hexagonrpcd 2>&1 | tail -10
echo '=== run with -R /'
systemd-run --unit=hx-test3 --collect --property=User=fastrpc --property=Group=fastrpc \
  /usr/bin/hexagonrpcd -f /dev/fastrpc-sdsp -d sdsp -s -R / 2>&1 | tail -2
sleep 8
systemctl is-active hx-test3.service
journalctl -u hx-test3 -n 30 --no-pager 2>&1 | tail -22
echo '=== iio'
for d in /sys/bus/iio/devices/iio:device*; do [ -e "$d" ] && echo "$d: $(cat $d/name 2>/dev/null)"; done
