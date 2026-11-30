#!/bin/sh
systemctl stop hexagonrpcd-sdsp.service 2>/dev/null
systemd-run --unit=hx-test2 --collect --property=User=fastrpc --property=Group=fastrpc \
  /usr/bin/hexagonrpcd -f /dev/fastrpc-sdsp -d sdsp -s 2>&1 | tail -2
sleep 8
systemctl is-active hx-test2.service
journalctl -u hx-test2 -n 30 --no-pager 2>&1 | tail -25
echo '=== iio'
for d in /sys/bus/iio/devices/iio:device*; do [ -e "$d" ] && echo "$d: $(cat $d/name 2>/dev/null)"; done
