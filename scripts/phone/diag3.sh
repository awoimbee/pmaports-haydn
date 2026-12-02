#!/bin/sh
apk fix --simulate 2>&1 | grep -v '^(' | head -10
echo "== errors from apk"
apk add --allow-untrusted --no-network /tmp/device-xiaomi-haydn-systemd-1-r0.apk 2>&1 | grep -viE '^OK|packages,' | head -10
echo "== dbus activation"; ls /usr/share/dbus-1/system-services/ 2>/dev/null | grep -i neard
