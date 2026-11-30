#!/bin/sh
set -e
tar xzf /tmp/modem.tar.gz -C /lib/firmware/qcom/sm8350/xiaomi/haydn/
chmod a+r /lib/firmware/qcom/sm8350/xiaomi/haydn/modem.mbn
ls -l /lib/firmware/qcom/sm8350/xiaomi/haydn/modem.mbn
echo '== start modem'
echo start > /sys/class/remoteproc/remoteproc1/state 2>&1 || echo 'start failed'
sleep 5
echo "modem state: $(cat /sys/class/remoteproc/remoteproc1/state)"
echo
dmesg | grep -i -E 'modem|mpss' | tail -10
