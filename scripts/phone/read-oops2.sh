#!/bin/sh
echo '=== oops strings (filtered)'
dd if=/dev/sda13 bs=4096 2>/dev/null | strings -n 6 | grep -aE 'Call trace|pc :|lr :|watchdog|soft lockup|BUG|panic|SError|camss|vfe|csid|csiphy|imx355|CPU:|Unable|Internal error|Oops' | tail -100
echo '=== oops raw tail'
dd if=/dev/sda13 bs=4096 2>/dev/null | strings -n 6 | tail -80
