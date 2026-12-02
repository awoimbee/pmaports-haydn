#!/bin/sh
apk version 2>/dev/null | head -0
apk policy device-xiaomi-haydn-systemd 2>&1 | head -6
echo "== apk -vv fix"
apk -vv fix --simulate 2>&1 | grep -iE 'error|fail|broken|missing|conflict|ERROR' | head -10
echo "== installed db status"
awk '/^P:/{p=$0} /^f:/{} /^F:/{} END{}' /lib/apk/db/installed
grep -B1 -A0 -E '^P:(device-xiaomi-haydn-systemd|neard-systemd)$' /lib/apk/db/installed
echo "== scripts state"; ls -la /lib/apk/db/ | head
apk -vv info 2>&1 | grep -iE 'error|broken' | head -5
