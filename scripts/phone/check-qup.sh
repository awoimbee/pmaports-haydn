#!/bin/sh
echo "=== uptime / kernel"; uptime; uname -r
echo
echo "=== i2c buses"
for b in /sys/bus/i2c/devices/i2c-*; do echo "$b: $(cat $b/name)"; done 2>/dev/null
echo
echo "=== i2c devices"
ls /sys/bus/i2c/devices/ 2>&1
echo
echo "=== serial devices"
ls /sys/bus/serial-base/devices/ 2>&1
echo
echo "=== bluetooth"
ls /sys/class/bluetooth/ 2>&1
dmesg | grep -i -E 'hci|bluetooth|qca|uart18|890000' | tail -12
echo
echo "=== nfc"
dmesg | grep -i -E 'nfc|nxp' | tail -8
ls /dev/nfc* 2>&1
echo
echo "=== qup / geni"
dmesg | grep -i -E 'geniqup|geni' | tail -12
echo
echo "=== ADSP / battmgr quick"
for p in /sys/class/power_supply/*; do [ -e "$p" ] && echo "$(basename $p): $(cat $p/capacity 2>/dev/null || cat $p/online 2>/dev/null)"; done
echo
echo "=== PCIe"
dmesg | grep -i -E 'pcie|ath11k' | tail -8
ls /sys/bus/pci/devices/
