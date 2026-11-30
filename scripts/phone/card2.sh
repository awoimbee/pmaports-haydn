#!/bin/sh
cat /proc/asound/cards
echo
dmesg | grep -iE 'asoc|snd-|card|wcd938' | tail -12
