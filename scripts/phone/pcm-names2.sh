#!/bin/sh
for dev in "hw:X11i,0" "hw:CARD=X11i,DEV=0" "hw:0,0"; do
  echo "--- $dev"
  aplay -D "$dev" -f S16_LE -r 48000 -c 2 -d 1 /dev/zero 2>&1 | tail -2
done
