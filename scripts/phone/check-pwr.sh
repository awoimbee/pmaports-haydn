#!/bin/sh
echo '=== TLMM state for WLAN/BT/PMU pins'
cat /sys/kernel/debug/gpio 2>/dev/null | grep -E 'gpio-6[0-9]|gpio-15[0-9]|gpio-9[0-9]|gpio-8[0-9]' | head -20
echo
echo '=== pwrseq / regulator state'
ls /sys/bus/platform/devices/wcn6855-pmu/
cat /sys/kernel/debug/regulator/regulator_summary 2>/dev/null | grep -E 'wcn|vreg_pmu' | head -12
echo
echo '=== pm8350 rails again'
grep -E 'pm8350_s1[012]|pm8350c_s1' /sys/kernel/debug/regulator/regulator_summary 2>/dev/null
echo
echo '=== dmesg wifi/bt power'
dmesg | grep -i -E 'wcn|pwrseq|pwrctrl|regulator.*fail' | tail -15
echo
echo '=== pwrctrl device probe ordering'
dmesg | grep -i -E 'pci_pwrctrl|wifi@0|pcieport' | tail -10
