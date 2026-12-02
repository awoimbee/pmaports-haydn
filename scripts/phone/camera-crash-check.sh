#!/bin/sh
echo '=== uptime'; uptime
echo '=== pstore'
ls -l /sys/fs/pstore/ 2>&1
for f in /sys/fs/pstore/*; do echo "--- $f"; head -80 "$f" 2>/dev/null; done
echo '=== dmesg crash keywords'
dmesg | grep -iE 'panic|Oops|BUG|Unable to handle|serror|SError|synchronous external|watchdog|vfe|csid|csiphy' | tail -40
echo '=== reboot reason'
cat /sys/class/remoteproc/remoteproc0/state 2>/dev/null
