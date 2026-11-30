#!/bin/bash
set -e
cd /tmp || exit 1
mkdir -p /tmp/sch-pages
for p in 28 57 62 68 69; do
  pdftoppm -f "$p" -l "$p" -r 150 -png "MI 11i/Mi 11i schematic+pcb.pdf" "/tmp/sch-pages/p$p" >/dev/null 2>&1
done
ls -lh /tmp/sch-pages
cp /tmp/sch-pages/*.png /mnt/c/Users/Arthur/AppData/Local/Temp/opencode/
