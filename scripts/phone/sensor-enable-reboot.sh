#!/bin/sh
BASE=/usr/share/qcom/sm8350/xiaomi/haydn
echo '=== finalize perms'
chown -R root:fastrpc $BASE/sensors $BASE/socinfo
chmod -R a+rX $BASE/sensors $BASE/socinfo
echo '=== enable'
systemctl enable hexagonrpcd-sdsp 2>&1 | tail -2
systemctl is-enabled hexagonrpcd-sdsp
echo '=== reboot'
sync
reboot
