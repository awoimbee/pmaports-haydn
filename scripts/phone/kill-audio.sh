#!/bin/sh
ps w | grep -E 'arecord|aplay|python3|sh -c' | grep -v grep | head -10
pkill arecord 2>/dev/null
pkill aplay 2>/dev/null
sleep 1
echo '--- after kill'
ps w | grep -E 'arecord|aplay' | grep -v grep | head
