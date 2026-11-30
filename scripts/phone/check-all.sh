#!/bin/sh
echo "=== uptime"; uptime
echo "=== kernel"; uname -r
echo
echo "=== remoteproc"
for r in /sys/class/remoteproc/*; do echo "$(basename $r): $(cat $r/name 2>/dev/null) $(cat $r/state 2>/dev/null)"; done
echo
echo "=== ADSP / PMIC GLINK dmesg"
dmesg | grep -i -E 'adsp|pmic_glink|battmgr|ucsi|charger_pd|power_supply' | tail -25
echo
echo "=== power supply"
ls /sys/class/power_supply/ 2>&1
for p in /sys/class/power_supply/*; do [ -e "$p" ] || continue; echo "--- $p"; cat "$p/uevent" 2>/dev/null | head -14; done
echo
echo "=== typec"
ls /sys/class/typec 2>&1
echo
echo "=== PCIe / wifi"
dmesg | grep -i -E 'pcie|ath11k|cnss|qca' | tail -30
echo
echo "=== PCI devices"
lspci -nn 2>/dev/null || ls /sys/bus/pci/devices/ 2>&1
echo
echo "=== bluetooth"
hciconfig -a 2>&1 | head -10
dmesg | grep -i -E 'bluetooth|hci_qca|qca6490|wcn6855' | tail -15
echo
echo "=== backlight"
ls /sys/class/backlight/ 2>&1
cat /sys/class/backlight/*/max_brightness 2>/dev/null
cat /sys/class/backlight/*/brightness 2>/dev/null
echo
echo "=== thermal"
ls /sys/class/thermal/thermal_zone0 2>/dev/null && head -c 0 /dev/null
for z in /sys/class/thermal/thermal_zone*/type; do printf '%s: ' "$z"; cat "$z"; done 2>/dev/null | head -8
echo
echo "=== modem/slpi/ipa"
cat /sys/class/remoteproc/*/name 2>/dev/null
dmesg | grep -i -E 'modem|slpi|ipa' | tail -15
echo
echo "=== nfc"
dmesg | grep -i nfc | tail -5
ls /dev/nfc* 2>&1
echo
echo "=== errors"
dmesg | grep -i -E 'error|fail|timed out' | grep -v -i 'btf\|module verif' | tail -20
