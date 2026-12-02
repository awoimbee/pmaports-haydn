#!/bin/sh
echo '=== libssc strings mount'
strings /usr/lib/libssc.so.2 | grep -iE 'mount|matrix|orient' | head -20
echo '=== registry grep mount'
grep -ril 'mount' /usr/share/qcom/sm8350/xiaomi/haydn/sensors/registry/ 2>/dev/null | head
echo '=== registry files'
ls /usr/share/qcom/sm8350/xiaomi/haydn/sensors/registry/ | head -20
echo '=== grep orientation in registry'
grep -rail 'orient' /usr/share/qcom/sm8350/xiaomi/haydn/sensors/registry/ 2>/dev/null | head
