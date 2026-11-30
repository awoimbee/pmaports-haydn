#!/bin/sh
echo '=== wireless userspace tools'
for t in iw iwconfig iwlist wpa_supplicant wpa_cli nmcli connmanctl dhcpcd udhcpc; do
  printf '%-16s ' $t; command -v $t || echo '-'
done
echo
echo '=== bring the interface up'
ip link set wlan0 up 2>&1
sleep 2
ip link show wlan0
echo
echo '=== installed pmOS packages (network related)'
apk info 2>/dev/null | grep -iE 'wpa|iw|wireless|network|dhcp' | head -10
