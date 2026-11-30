#!/bin/bash
cd ~/code/haydn-pmos || exit 1
for p in dump/partitions/abl_a.img.zst; do
  echo "===$p"
  zstd -dc "$p" | strings -a | rg -i 'uart|console|sbu' | sort -u | head -120
done
