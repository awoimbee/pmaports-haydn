#!/bin/sh
echo '=== kernel config'
zcat /proc/config.gz 2>/dev/null | grep -E 'CONFIG_QRTR|CONFIG_RPMSG|CONFIG_QCOM_SMD|CONFIG_QCOM_GLINK|CONFIG_IIO' | head -30 || echo no-configgz
echo '=== modules qrtr'
ls /lib/modules/$(uname -r)/kernel/net/qrtr/ 2>&1
lsmod | grep -iE 'qrtr|glink|rpmsg|fastrpc' 
echo '=== qrtr modules'
modprobe qrtr 2>&1; sleep 1; ls /sys/bus/qrtr/devices/ 2>&1
echo '=== ssccli help'
ssccli --help 2>&1 | head -20
echo '=== ssccli run'
ssccli 2>&1 | head -20
