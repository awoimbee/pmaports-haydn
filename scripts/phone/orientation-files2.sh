#!/bin/sh
B=/usr/share/qcom/sm8350/xiaomi/haydn/sensors/registry/registry
echo '=== lsm6dso files'
ls -l $B | grep -i lsm6
echo '=== placement/accel files content'
for f in $(ls $B | grep -iE 'lsm6.*(placement|accel|orient)'); do
  echo "--- $f"
  strings -n 3 "$B/$f" | head -6
done
echo '=== all registry names'
ls $B | head -60
