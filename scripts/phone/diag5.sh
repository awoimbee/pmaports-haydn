#!/bin/sh
apk fix --simulate 2>&1 | head -20
echo "== log"; tail -25 /var/log/apk.log 2>/dev/null
