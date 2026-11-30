#!/bin/sh
echo '=== enable + poll'
nfctool -d nfc0 -1 2>&1 | head -5
timeout 15 nfctool -d nfc0 -p 2>&1 | head -40
echo "poll exit=$?"
echo
echo '=== device state'
nfctool -l 2>&1
echo
echo '=== neard log'
journalctl -b --no-pager 2>/dev/null | grep -i -E 'neard|nci|poll|rf' | tail -30
echo
echo '=== dmesg'
dmesg | grep -iE 'nfc|nxp|nci' | tail -15
