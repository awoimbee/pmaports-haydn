#!/bin/sh
echo '=== tools'
for t in iw nmcli wpa_cli; do printf '%-8s %s\n' "$t" "$(command -v $t || echo -)"; done
echo
echo '=== nmcli device status'
nmcli device status 2>&1 | head -6
echo
echo '=== rescan + list'
nmcli device wifi rescan 2>&1 | head -2
sleep 4
nmcli -f SSID,BSSID,CHAN,SIGNAL,SECURITY device wifi list 2>&1 | head -12
echo
echo '=== iw scan count'
iw dev wlan0 scan 2>&1 | grep -c 'SSID:'
