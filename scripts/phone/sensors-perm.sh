#!/bin/sh
echo '=== paths'
ls -ld /vendor /vendor/etc /vendor/etc/sensors
ls -l /vendor/etc/sensors/sns_reg_config /vendor/etc/sensors/config | head
echo '=== read as fastrpc'
sudo -u fastrpc head -c 32 /vendor/etc/sensors/sns_reg_config && echo ' <- ok'
echo '=== find oemconfig in rootfs'
find / -name 'oemconfig.so' 2>/dev/null | head
echo '=== strings oemconfig path'
strings /usr/bin/hexagonrpcd | grep -iE 'oemconfig|sns_reg|registry|/vendor' | head -20
