#!/bin/sh
echo '=== ipa firmware on device'
ls -l /lib/firmware/qcom/sm8350/xiaomi/haydn/ | grep -i ipa
echo '=== haydn fw count'
ls /lib/firmware/qcom/sm8350/xiaomi/haydn/ | wc -l
echo '=== modem files'
ls -l /lib/firmware/qcom/sm8350/xiaomi/haydn/modem.* 2>&1 | head -4
echo '=== jsn'
ls /lib/firmware/qcom/*.jsn
