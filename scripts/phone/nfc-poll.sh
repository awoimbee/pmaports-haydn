#!/bin/sh
rfkill unblock nfc 2>&1
echo '=== nfctool help'
nfctool --help 2>&1 | head -30
echo
echo '=== poll for 12 s'
timeout 14 nfctool -p 2>&1 | head -30
echo "exit=$?"
echo
echo '=== neard log'
journalctl -b --no-pager 2>/dev/null | grep -i -E 'neard|nfc|nci' | tail -25
echo
echo '=== dmesg nfc'
dmesg | grep -iE 'nfc|nxp' | tail -10
