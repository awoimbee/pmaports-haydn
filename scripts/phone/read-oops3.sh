#!/bin/sh
echo '=== search sda15 for our crash'
dd if=/dev/sda15 bs=4096 2>/dev/null | strings -n 5 | grep -aE 'watchdog|soft lockup|hard LOCKUP|Call trace|pc : |lr : |BUG:|Kernel panic|SError|Internal error|camss|vfe|csid|csiphy|imx355|CPU: [0-9]|Comm:' | tail -120
echo '=== tail of sda15 strings'
dd if=/dev/sda15 bs=4096 2>/dev/null | strings -n 5 | tail -60
