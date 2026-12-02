#!/bin/sh
apk add --allow-untrusted --no-network /tmp/device-xiaomi-haydn-1-r1.apk 2>&1 | tail -3
echo "== state"; apk fix --simulate 2>&1 | tail -1
apk info -v 2>/dev/null | grep -E '^(device-xiaomi|alsa-ucm-conf-xiaomi)'
apk info --who-owns /usr/lib/systemd/system/neard.service
ls /usr/lib/systemd/system-preset/ | grep -c haydn
