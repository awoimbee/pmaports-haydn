#!/bin/sh
echo '=== interface'
ip link show wlan0 2>&1
echo
echo '=== mac / phy'
cat /sys/class/ieee80211/phy0/macaddress 2>&1
cat /sys/class/net/wlan0/address 2>&1
echo
echo '=== rfkill'
cat /proc/net/dev | head -5
command -v rfkill >/dev/null && rfkill list
echo
echo '=== iw dev'
command -v iw >/dev/null && iw dev || echo 'iw not installed'
echo
echo '=== firmware log'
dmesg | grep -iE 'ath11k|wmi|htt' | tail -15
echo
echo '=== firmware version'
cat /sys/module/ath11k/parameters/* 2>/dev/null | head -0
ethtool -i wlan0 2>/dev/null || true
