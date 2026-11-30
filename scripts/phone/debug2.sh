#!/bin/sh
echo '=== wcn pmu'
ls -d /sys/bus/platform/devices/*wcn* 2>&1
for d in /sys/bus/platform/devices/*wcn*; do
  [ -e "$d" ] || continue
  echo "$d -> $(readlink -f $d/driver 2>/dev/null | xargs -r basename)"
done
echo '=== pwrctrl devices/drivers'
ls /sys/bus/platform/drivers/ | grep -i pwr
ls /sys/bus/platform/devices/ | grep -i 'pci17cb\|wifi' 2>&1
echo '=== wcn dmesg'
dmesg | grep -i -E 'wcn|pwrseq|pwrctrl' | tail -20
echo '=== pcieport'
ls /sys/bus/pci/devices/0000:00:00.0/ 2>/dev/null | head -5
cat /sys/bus/pci/devices/0000:00:00.0/secondary_bus_number 2>/dev/null
echo '=== battery capacity'
for f in capacity status voltage_now current_now charge_full charge_now power_now; do
  printf '%s: ' "$f"; cat /sys/class/power_supply/qcom-battmgr-bat/$f 2>/dev/null || echo -
done
echo '=== battmgr dmesg head'
dmesg | grep -i battmgr | head -12
echo '=== modem'
dmesg | grep -i -E 'modem|mpss' | tail -12
echo '=== ipa memory-region'
dmesg | grep -i ipa | tail -6
echo '=== i2c devices'
ls /sys/bus/i2c/devices/ 2>&1
echo '=== bluetooth/hci'
ls /sys/class/bluetooth/ 2>&1
dmesg | grep -i -E 'hci|uart18|serial.*890000|qca' | tail -12
echo '=== nfc dmesg'
dmesg | grep -i -E 'nfc|nxp' | tail -8
