#!/bin/sh
echo '=== uptime/kernel'; uptime; uname -r
echo
echo '=== sound card'; cat /proc/asound/cards
echo
echo '=== TX soundwire init'
dmesg | grep -iE 'sdw-master-3|swr|soundwire|wcd938' | tail -12
echo
echo '=== haptics'
lsmod | grep -i pm8350b
dmesg | grep -iE 'haptics|8350b' | tail -8
grep -i -A4 'pm8350b-haptics' /proc/bus/input/devices 2>/dev/null
echo
echo '=== nfc'
grep -iE 'nfc' /proc/interrupts
dmesg | grep -iE 'nfc|nxp' | tail -5
echo
echo '=== lpi pinctrl module'
lsmod | grep -i lpass
