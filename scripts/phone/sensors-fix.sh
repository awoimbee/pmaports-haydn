#!/bin/sh
echo '=== udev rule'
cat /usr/lib/udev/rules.d/10-fastrpc.rules 2>/dev/null
echo '=== reload + trigger'
udevadm control --reload-rules
udevadm trigger --subsystem-match=misc
sleep 1
ls -l /dev/fastrpc-*
echo '=== restart service'
systemctl restart hexagonrpcd-sdsp.service
sleep 5
systemctl is-active hexagonrpcd-sdsp.service
journalctl -u hexagonrpcd-sdsp.service -n 25 --no-pager 2>&1 | tail -20
echo '=== iio'
ls /sys/bus/iio/devices 2>&1
for d in /sys/bus/iio/devices/iio:device*; do [ -e "$d" ] && echo "$d: $(cat $d/name 2>/dev/null)"; done
