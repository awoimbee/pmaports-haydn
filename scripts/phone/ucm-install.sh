#!/bin/sh
apk add --allow-untrusted --no-network /tmp/ucm-r1.apk 2>&1 | tail -1
apk info -v 2>/dev/null | grep alsa-ucm-conf-xiaomi
sha256sum /usr/share/alsa/ucm2/Xiaomi/Mi11i/HiFi.conf
rm -rf /tmp/pa-probe
sync
systemctl reboot
