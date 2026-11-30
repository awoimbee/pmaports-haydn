#!/bin/sh
echo '=== tools'
for t in lpunpack lpdump lpmake simg2img; do command -v $t || echo "$t: no"; done
echo '=== super'
ls -l /dev/disk/by-partlabel/super /dev/block/by-name/super 2>&1
echo '=== block devs'
lsblk -o NAME,SIZE,TYPE,FSTYPE,LABEL 2>/dev/null | head -30
