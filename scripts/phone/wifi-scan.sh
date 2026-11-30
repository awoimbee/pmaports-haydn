#!/bin/sh
echo '=== radio / device state'
nmcli radio wifi on 2>&1
sleep 2
nmcli device status 2>&1
echo
echo '=== rescan'
nmcli device wifi rescan 2>&1
sleep 6
echo
echo '=== visible networks (first 15)'
nmcli -f SSID,BSSID,CHAN,SIGNAL,SECURITY device wifi list 2>&1 | head -16
echo
echo '=== interface counters after scan'
cat /proc/net/dev | grep wlan0
echo
echo '=== any firmware errors?'
dmesg | tail -5
