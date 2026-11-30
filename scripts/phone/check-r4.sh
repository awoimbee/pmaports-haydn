#!/bin/sh
echo '=== kernel / uptime'; uname -r; uptime
echo
echo '=== PCIe + ath11k'
dmesg | grep -i -E 'pcie|ath11k|wcn' | tail -25
echo '--- pci devices:'
ls /sys/bus/pci/devices/
echo
echo '=== rails'
grep -E 'pm8350_s1[012]|pm8350c_s1' /sys/kernel/debug/regulator/regulator_summary
echo
echo '=== bluetooth'
ls /sys/class/bluetooth/ 2>&1
cat /sys/kernel/debug/pwrseq 2>/dev/null | tail -8
grep -E 'gpio6[45] |gpio153 ' /sys/kernel/debug/gpio
dmesg | grep -i -E 'hci0|qca' | tail -6
echo
echo '=== audio'
dmesg | grep -i -E 'wcd938|lpass|macro|soundwire|asoc|snd|sm8250' | tail -25
ls /sys/class/sound/ 2>&1
cat /proc/asound/cards 2>&1 | head -10
ls /sys/kernel/debug/asoc/ 2>&1 | head
echo
echo '=== i2c amps'
ls /sys/bus/i2c/devices/ | tr '\n' ' '
echo
echo '=== errors'
dmesg | grep -i -E 'error|fail' | grep -v -i 'btf\|module verif\|uevent\|Restrict' | tail -12
