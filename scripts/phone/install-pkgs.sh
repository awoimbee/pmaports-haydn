#!/bin/sh
set -e
echo "== installed before"; apk info -v 2>/dev/null | grep -E '^(alsa-ucm-conf-xiaomi-haydn|device-xiaomi-haydn|linux-postmarketos-qcom-sm8350)' || true
apk add --allow-untrusted --no-network /tmp/alsa-ucm-conf-xiaomi-haydn-1-r0.apk /tmp/device-xiaomi-haydn-1-r0.apk /tmp/device-xiaomi-haydn-systemd-1-r0.apk 2>&1 | tail -4
echo "== ucm"; sha256sum /usr/share/alsa/ucm2/Xiaomi/Mi11i/HiFi.conf
echo "== preset"; cat /usr/lib/systemd/system-preset/80-device-xiaomi-haydn.preset 2>&1
systemctl preset neard.service 2>&1; systemctl is-enabled neard.service 2>&1
ls -l /etc/systemd/system/multi-user.target.wants/neard.service 2>&1
echo "== modules dir"
if [ -d /lib/modules/7.3.0/7.3.0 ]; then
	echo "nested 7.3.0 dir present (installer extracted one level too deep)"
fi
