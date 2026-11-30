#!/bin/bash
cd /tmp || exit 1
base="https://tuzhijie.oss-cn-hangzhou.aliyuncs.com/upload/shouji/xiaomi/Redmi%20K40Pro/Xiaomi-Redmi-K40-Pro-haydn-sch-pdf"
for i in 1 2 3 4; do
  echo "== $i"
  curl -L -s -o "haydn-prev-$i.jpg" -w '%{http_code} %{size_download}\n' \
    -e 'https://www.tuzhijie.com/mobile_sch/3875.html' \
    -A 'Mozilla/5.0' "$base-$i.jpg"
done
ls -lh haydn-prev-*.jpg 2>/dev/null
file haydn-prev-*.jpg 2>/dev/null
