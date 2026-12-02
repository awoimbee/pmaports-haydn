#!/bin/sh
apk add --allow-untrusted --no-network /tmp/device-xiaomi-haydn-1-r0.apk 2>&1 | tail -1
sed -i '/^device-xiaomi-haydn-systemd/d' /etc/apk/world
apk del device-xiaomi-haydn-systemd 2>&1 | tail -1
apk fix neard-systemd 2>&1 | tail -1
echo "== owner"; apk info --who-owns /usr/lib/systemd/system/neard.service
ls /usr/lib/systemd/system-preset/ | grep -c haydn
echo "== apk state"; apk fix --simulate 2>&1 | tail -1
apk info -v 2>/dev/null | grep -E '^(device-xiaomi|alsa-ucm-conf-xiaomi)'
