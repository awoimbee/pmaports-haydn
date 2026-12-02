#!/bin/sh
echo '=== journal uid 10000'
journalctl -b _UID=10000 --no-pager -o short 2>&1 | grep -iE 'pipewire|wireplumber|alsa|ucm|spa|card' | tail -40
echo '=== wireplumber config'
cat /usr/share/wireplumber/wireplumber.conf | head -40
echo '=== conf.d'
ls /usr/share/wireplumber/wireplumber.conf.d/ 2>&1
grep -rn 'alsa' /usr/share/wireplumber/wireplumber.conf.d/ 2>/dev/null | head
