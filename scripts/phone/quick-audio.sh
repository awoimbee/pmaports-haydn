#!/bin/sh
uptime
cat /proc/asound/cards
dmesg | grep -iE 'asoc|sound|macro' | tail -8
