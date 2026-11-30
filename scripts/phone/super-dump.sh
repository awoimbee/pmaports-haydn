#!/bin/sh
echo '=== lpdump'
lpdump /dev/disk/by-partlabel/super 2>&1 | head -30
echo '=== lpunpack help'
lpunpack --help 2>&1 | head -20
