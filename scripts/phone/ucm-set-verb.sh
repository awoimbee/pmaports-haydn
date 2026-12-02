#!/bin/sh
echo '=== set verb'
alsaucm -c hw:0 set _verb HiFi 2>&1 | head -10
echo '=== list devices'
alsaucm -c hw:0 list devices 2>&1 | head -10
echo '=== strace openat failures'
strace -f -e trace=openat alsaucm -c hw:0 set _verb HiFi 2>&1 | grep -E 'ENOENT|ucm2' | tail -30
