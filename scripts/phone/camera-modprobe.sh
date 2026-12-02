#!/bin/sh
echo '=== modules.alias camss'
grep -i 'sm8350-camss' /lib/modules/7.3.0/modules.alias 2>&1 | head
echo '=== lsmod before'
lsmod | head
echo '=== modprobe camss'
modprobe -v qcom_camss 2>&1
echo '=== modprobe cci'
modprobe -v i2c_qcom_cci 2>&1
echo '=== modprobe pm8008'
modprobe -v qcom_pm8008 2>&1
echo '=== modprobe imx355'
modprobe -v imx355 2>&1
echo '=== lsmod after'
lsmod
echo '=== dmesg tail'
dmesg | tail -20
