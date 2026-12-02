#!/bin/sh
echo "== owner"; apk info --who-owns /usr/lib/systemd/system/neard.service 2>&1
apk info -L neard-systemd 2>/dev/null | head; apk info -v 2>/dev/null | grep -i neard
echo "== apk add verbose"
apk add --allow-untrusted --no-network -v /tmp/device-xiaomi-haydn-systemd-1-r0.apk 2>&1 | grep -iE 'error|conflict|overwrite|trying' | head -8
echo "== world"; grep -nE 'haydn|neard|sm8350' /etc/apk/world
echo "== kernel pkg"; apk info -v 2>/dev/null | grep linux-postmarketos
