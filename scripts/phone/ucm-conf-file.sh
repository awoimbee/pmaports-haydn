#!/bin/sh
echo '=== ucm.conf'
cat /usr/share/alsa/ucm2/ucm.conf
echo '=== alsa.conf ucm section'
grep -n -i -A6 'ucm' /usr/share/alsa/alsa.conf | head -30
echo '=== tree'
find /usr/share/alsa/ucm2 -maxdepth 2 -type d | head -20
