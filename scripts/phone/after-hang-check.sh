#!/bin/sh
echo '=== uptime'; uptime; cut -d' ' -f1 /proc/uptime
echo '=== pstore'; ls -l /sys/fs/pstore/ 2>&1; for f in /sys/fs/pstore/*; do echo "--- $f"; cat "$f" 2>/dev/null | tail -40; done
echo '=== journal previous boot camera'
journalctl -b -1 -k --no-pager 2>/dev/null | grep -iE 'camss|vfe|csid|csiphy|imx355|SError|panic|Unable|Oops|BUG|watchdog' | tail -40
echo '=== current dmesg tail'; dmesg | tail -5
