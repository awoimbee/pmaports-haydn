#!/bin/sh
B=/usr/share/qcom/sm8350/xiaomi/haydn/sensors/registry/registry
for f in lsm6dso_0_platform.orient ak0991x_0_platform.orient sns_device_orient_platform.config; do
  echo "=== $f"
  ls -l $B/$f 2>&1
  xxd "$B/$f" 2>/dev/null | head -12
  echo '--- strings'
  strings -n 2 "$B/$f" 2>/dev/null | head -20
done
echo '=== lsm6dso_0_platform head'
xxd $B/lsm6dso_0_platform 2>/dev/null | head -20
strings -n 3 $B/lsm6dso_0_platform 2>/dev/null | head -30
