#!/bin/sh
apk info -v 2>/dev/null | grep -E '^(alsa-ucm-conf-xiaomi-haydn|device-xiaomi-haydn)'
echo "== apk fix dry-run"; apk fix --simulate 2>&1 | tail -5
echo "== apk errors"; apk audit --system 2>/dev/null | head -0
apk add --simulate --allow-untrusted --no-network /tmp/device-xiaomi-haydn-1-r0.apk 2>&1 | tail -6
echo "== unit"; cat /usr/lib/systemd/system/neard.service | sed -n '/Install/,$p'
echo "== neard"; systemctl status neard.service --no-pager 2>&1 | head -6
ls /sys/class/nfc 2>&1
