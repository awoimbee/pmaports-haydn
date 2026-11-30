#!/bin/bash
cd /mnt/c/Users/Arthur || exit 1
for f in haydn-dtbo-noop.img haydn-dtbo-stock-noop.img haydn-dtbo-allnoop.img; do
  echo "===$f"
  ls -l "$f"
  xxd -l 64 "$f"
done
