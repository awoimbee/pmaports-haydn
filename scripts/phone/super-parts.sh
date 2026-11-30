#!/bin/sh
echo '=== super partitions'
lpdump /dev/disk/by-partlabel/super 2>/dev/null | grep -E '^\s+Name:|Extents' | head -40
echo '=== space'
df -h / /tmp | tail -2
