#!/bin/sh
echo '=== install package'
apk add --allow-untrusted /tmp/hexagonrpcd-conf-xiaomi-haydn-1-r0.apk 2>&1 | tail -6
echo '=== files'
cat /usr/share/qcom/sm8350/xiaomi/haydn/socinfo/soc_id
ls -l /etc/systemd/system/hexagonrpcd-sdsp.service.d/
ls -l /etc/systemd/system/multi-user.target.wants/hexagonrpcd-sdsp.service
echo '=== restart'
systemctl daemon-reload
systemctl restart hexagonrpcd-sdsp
sleep 5
systemctl is-active hexagonrpcd-sdsp
timeout 8 ssccli --sensor accelerometer --timeout 5 2>&1 | tail -2
timeout 8 ssccli --sensor gyroscope --timeout 5 2>&1 | tail -2
echo '=== dmesg'
dmesg | grep -iE 'sensor_process|crash detected' | tail -3
