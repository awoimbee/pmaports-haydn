#!/bin/sh
echo '=== pcie probe'
dmesg | grep -E 'qcom-pcie|diag:' | tail -14
echo
echo '=== driver bound?'
ls -l /sys/bus/platform/devices/1c00000.pcie/driver 2>&1
echo
echo '=== debugfs root entries matching pcie'
ls -d /sys/kernel/debug/*pcie* 2>&1
echo
echo '=== kernel/modules version'
uname -r; ls /lib/modules/7.2.0 | head -3
