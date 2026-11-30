#!/bin/sh
echo '=== nfc devices'
ls -l /dev/nfc* 2>&1
ls /sys/class/nfc/ 2>&1
rfkill list 2>&1 | head -10
echo
echo '=== install neard'
apk add neard 2>&1 | tail -4
echo
echo '=== neard help'
/usr/libexec/nfc/neard --help 2>&1 | head -20
echo
echo '=== start neard'
pkill -f neard 2>/dev/null
/usr/libexec/nfc/neard -d 2>&1 | tail -3
sleep 2
pgrep -a neard
echo
echo '=== nfctool'
nfctool -l 2>&1 | head -20
nfctool --list 2>&1 | head -20
echo
echo '=== neard log (journal)'
journalctl -b -n 30 --no-pager 2>/dev/null | grep -i neard | tail -15
