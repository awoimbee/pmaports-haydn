#!/bin/sh
echo '=== hw2.0 firmware set (HW20 uses this dir)'
ls -l /lib/firmware/ath11k/WCN6855/hw2.0/
echo
echo '=== ath11k boot log'
dmesg | grep -iE 'ath11k|mhi|qmi|wmi|firmware crashed' | tail -22
echo
echo '=== devices'
ls /sys/class/ieee80211/ 2>&1
ls /sys/class/net/ 2>&1
echo
echo '=== pci'
ls /sys/bus/pci/devices/
