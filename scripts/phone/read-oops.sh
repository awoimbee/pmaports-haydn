#!/bin/sh
echo '=== mtd'; cat /proc/mtd 2>&1
echo '=== read oops partition text'
dd if=/dev/mtd0 bs=4096 2>/dev/null | strings | grep -aE 'Call trace|pc :|lr :|BUG|panic|Unable|SError|synchronous|watchdog|camss|vfe|csid|csiphy|imx355|CPU:' | tail -80
echo '=== raw tail'
dd if=/dev/mtd0 bs=4096 2>/dev/null | strings | tail -60
