#!/bin/sh
echo '=== unbind nxp-nci'
echo 0-0028 > /sys/bus/i2c/drivers/nxp-nci_i2c/unbind 2>&1
sleep 0.5
echo '=== probe addresses on i2c-0'
for a in 0x28 0x29 0x2a 0x2b; do
  printf '%s: ' $a
  i2cget -y 0 $a 0 2>&1 | head -1
done
echo '=== i2cdetect'
i2cdetect -y -r 0 2>&1 | tail -10
echo '=== rebind'
echo 0-0028 > /sys/bus/i2c/drivers/nxp-nci_i2c/bind 2>&1
sleep 0.5
readlink -f /sys/bus/i2c/devices/0-0028/driver
