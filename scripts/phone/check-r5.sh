#!/bin/sh
echo '=== kernel / uptime'; uname -r; uptime
echo
echo '=== BT: pwrseq, gpio, hci'
grep -E 'gpio6[45] |gpio(68|69|70|71) ' /sys/kernel/debug/gpio
cat /sys/kernel/debug/pwrseq | grep -A2 'bluetooth-enable'
ls /sys/class/bluetooth/ 2>&1
dmesg | grep -i -E 'hci0|bluetooth|qca' | tail -12
echo
echo '=== PCIe / wifi'
dmesg | grep -i -E 'pcie|ath11k|wcn' | tail -8
ls /sys/bus/pci/devices/
echo
echo '=== IPA'
dmesg | grep -i ipa | tail -6
echo
echo '=== modem'
cat /sys/class/remoteproc/remoteproc1/state 2>/dev/null
dmesg | grep -i -E 'mpss|modem' | tail -4
echo
echo '=== audio'
dmesg | grep -i -E 'wcd938|soundwire|snd-sm8250|asoc' | tail -8
