#!/bin/sh
ls /lib/modules/7.3.0/kernel/net/netconsole.ko* 2>&1
modprobe netconsole "netconsole=6666@172.16.42.1/usb0,6666@172.16.42.2/46:f4:18:7f:0b:c2" 2>&1
dmesg | tail -5
