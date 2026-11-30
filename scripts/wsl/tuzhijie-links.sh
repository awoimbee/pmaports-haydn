#!/bin/bash
cd /tmp || exit 1
curl -L -s 'https://www.tuzhijie.com/mobile_sch/3875.html' -o tuzhijie.html
echo "bytes: $(wc -c < tuzhijie.html)"
grep -oE 'https?://[^"'"'"' <>]+' tuzhijie.html | grep -iE 'haydn|k40|3875|download|pdf|zip|7z|rar' | sort -u | head -50
