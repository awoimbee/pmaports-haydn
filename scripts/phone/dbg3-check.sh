#!/bin/sh
echo '=== DBG3 order'
dmesg | grep -E 'DBG3|DBG after GLOBAL_EN 1|Enable\(1\)' | tail -12
echo
echo '=== sound node dai links (vendor)'
