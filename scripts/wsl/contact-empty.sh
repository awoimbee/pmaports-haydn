#!/bin/bash
set -e
cd /tmp/burst-empty
ls | wc -l
ffmpeg -hide_banner -loglevel error -framerate 30 -i 'f_%04d.png' \
  -vf "select='not(mod(n,15))',scale=320:180,tile=5x8" \
  -frames:v 1 /tmp/contact-empty.png -y
ls -lh /tmp/contact-empty.png
cp /tmp/contact-empty.png /mnt/c/Users/Arthur/AppData/Local/Temp/opencode/contact-empty.png
