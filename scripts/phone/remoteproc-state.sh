#!/bin/sh
for r in /sys/class/remoteproc/remoteproc*; do
  echo "$r: $(cat $r/name 2>/dev/null) state=$(cat $r/state 2>/dev/null)"
done
echo '=== dmesg adsp/q6'
dmesg | grep -iE 'adsp|q6|remoteproc|lpass|glink|apr' | tail -20
