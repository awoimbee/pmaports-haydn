#!/bin/sh
# install modules only (no reboot)
set -e
REL=7.3.0
rm -rf "/lib/modules/$REL"
mkdir -p "/lib/modules/$REL"
tar xzf /tmp/modules.tar.gz -C "/lib/modules/$REL"
depmod -a "$REL"
echo '=== netconsole module'
ls /lib/modules/$REL/kernel/net/netconsole.ko* 2>&1
modprobe netconsole "netconsole=6666@172.16.42.1/usb0,6666@172.16.42.2/46:f4:18:7f:0b:c2" 2>&1
dmesg | tail -6
