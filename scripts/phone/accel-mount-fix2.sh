#!/bin/sh
set -e
B=/usr/share/qcom/sm8350/xiaomi/haydn
CFG=$B/sensors/config/sm8350_lsm6dso_0.json
REG=$B/sensors/registry/registry/lsm6dso_0_platform.placement
cp /tmp/lsm6dso_0_new.json "$CFG"
chown root:fastrpc "$CFG"; chmod 644 "$CFG"
sed -i 's/"8":{"type":"flt","ver":"0","data":"1.00000000"}/"8":{"type":"flt","ver":"0","data":"-1.00000000"}/' "$REG"
chown root:fastrpc "$REG"; chmod 644 "$REG"
echo '=== config placement'
grep -n -A6 '"\.placement"' "$CFG" | head -8
echo '=== registry matrix'
strings -n 3 "$REG" | head -1
sync
echo reboot
reboot
