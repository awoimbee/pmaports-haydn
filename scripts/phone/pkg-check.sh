#!/bin/sh
apk info -e device-xiaomi-haydn 2>&1
apk info -e alsa-ucm-conf-xiaomi-haydn 2>&1
apk info -R device-xiaomi-haydn 2>&1 | head -20
echo '=== repo'
grep -rn 'haydn\|local' /etc/apk/repositories 2>&1
ls /var/cache/apk/*h ay dn* 2>/dev/null | head
