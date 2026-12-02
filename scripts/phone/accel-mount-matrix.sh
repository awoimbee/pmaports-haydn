#!/bin/sh
# Set the accelerometer mount matrix to a 180 deg rotation about Z.
# The vendor registry ships an all-zero "placement"; libssc then uses
# identity and the screen ends up upside down.
B=/usr/share/qcom/sm8350/xiaomi/haydn/sensors/registry/registry
F=$B/lsm6dso_0_platform.placement
[ -f "$F" ] || { echo "missing $F"; exit 1; }
cp "$F" /tmp/placement.bak
sed -i 's/"0":{"type":"flt","ver":"0","data":"0.00000000"}/"0":{"type":"flt","ver":"0","data":"-1.00000000"}/' "$F"
sed -i 's/"4":{"type":"flt","ver":"0","data":"0.00000000"}/"4":{"type":"flt","ver":"0","data":"-1.00000000"}/' "$F"
sed -i 's/"8":{"type":"flt","ver":"0","data":"0.00000000"}/"8":{"type":"flt","ver":"0","data":"1.00000000"}/' "$F"
chown root:fastrpc "$F"; chmod 644 "$F"
echo '=== new placement'; strings -n 3 "$F" | head -1
sync
echo reboot
reboot
