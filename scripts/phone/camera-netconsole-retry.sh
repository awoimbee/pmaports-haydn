#!/bin/sh
REL=7.3.0
ls /lib/modules/$REL/kernel/drivers/net/netconsole.ko* 2>&1
depmod -a "$REL" 2>&1 | head -3
modprobe -v netconsole "netconsole=6666@172.16.42.1/usb0,6666@172.16.42.2/46:f4:18:7f:0b:c2" 2>&1
dmesg | tail -8
