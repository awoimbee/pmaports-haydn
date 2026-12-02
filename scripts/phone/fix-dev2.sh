#!/bin/sh
apk del device-xiaomi-haydn-systemd 2>&1 | head -6
echo "== rdeps"; apk info -r device-xiaomi-haydn-systemd 2>&1 | head
echo "== install_if"; awk '/^P:device-xiaomi-haydn-systemd$/{f=1} f&&/^i:/{print; f=0}' /lib/apk/db/installed
grep -n '^device-xiaomi\|^systemd$\|^postmarketos-base-systemd' /etc/apk/world
