#!/bin/sh
systemctl disable neard.service 2>&1 | tail -2
apk del device-xiaomi-haydn-systemd 2>&1 | tail -2
apk fix neard-systemd 2>&1 | tail -2
apk info --who-owns /usr/lib/systemd/system/neard.service 2>&1
ls /usr/lib/systemd/system-preset/ | grep haydn || echo "preset gone"
ls -l /etc/systemd/system/dbus-org.neard.service 2>&1
echo "== apk state"; apk fix --simulate 2>&1 | tail -2
