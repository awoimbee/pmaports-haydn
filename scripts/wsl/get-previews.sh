#!/bin/bash
cd /tmp || exit 1
base="https://tuzhijie.oss-cn-hangzhou.aliyuncs.com/upload/shouji/xiaomi/Redmi%20K40Pro/Xiaomi-Redmi-K40-Pro-haydn-sch-pdf"
for i in 1 2 3 4; do
  curl -L --fail -o "haydn-prev-$i.jpg" "$base-$i.jpg"
done
ls -lh haydn-prev-*.jpg
file haydn-prev-*.jpg
cp haydn-prev-*.jpg /mnt/c/Users/Arthur/AppData/Local/Temp/opencode/
