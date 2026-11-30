#!/bin/sh
echo '=== network'
ip -4 addr show wlan0 2>/dev/null | grep inet
echo
echo '=== install qbootctl'
apk add qbootctl 2>&1 | tail -5
command -v qbootctl || { echo 'not installed'; exit 1; }
echo
echo '=== help'
qbootctl -h 2>&1 | head -20
echo
echo '=== current state'
qbootctl -c 2>&1 | head -5
qbootctl -b 2>&1 | head -10
