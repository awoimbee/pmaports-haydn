#!/bin/sh
echo '=== SYNOPSIS (evidence snapshot)'
echo "kernel:      $(uname -r)"
echo "cmdline:     $(tr ' ' '\n' < /proc/cmdline | grep -c '^panic=') panic= entries (0 = safe)"
echo "slot:        $(tr ' ' '\n' < /proc/cmdline | grep -o 'slot_suffix=[a-z_]*')"
echo
echo "battery:     $(cat /sys/class/power_supply/qcom-battmgr-bat/capacity)% $(cat /sys/class/power_supply/qcom-battmgr-bat/status)"
echo "typec:       $(ls /sys/class/typec | tr '\n' ' ')"
echo "backlight:   $(cat /sys/class/backlight/*/brightness)/$(cat /sys/class/backlight/*/max_brightness)"
echo "thermal:     $(ls /sys/class/thermal | grep -c thermal_zone) zones"
echo "bluetooth:   $(ls /sys/class/bluetooth) $(hciconfig hci0 2>/dev/null | sed -n '2p' | tr -s ' ')"
echo "adsp/slpi:   $(cat /sys/class/remoteproc/remoteproc0/state) / $(cat /sys/class/remoteproc/remoteproc2/state)"
echo "modem:       $(cat /sys/class/remoteproc/remoteproc1/state)"
echo "ipa:         $(dmesg | grep -c 'IPA driver setup completed successfully') (1 = up)"
echo "pcie:        $(ls /sys/bus/pci/devices/ | tr '\n' ' ')"
echo "wifi:        $(ls /sys/class/ieee80211/ 2>/dev/null | tr '\n' ' ')$(cat /sys/class/net/wlan0/address 2>/dev/null) $(cat /sys/class/net/wlan0/operstate 2>/dev/null)"
echo "cs35l41:     $(ls /sys/bus/i2c/devices/ | grep -cE '[0-9]+-004[01]') amps"
echo "soundcard:   $(cat /proc/asound/cards 2>/dev/null | grep -c '^ *[0-9]') card(s)"
echo "nfc:         $(ls /sys/bus/i2c/devices/ | grep -c '0-0028') device, status=$(cat /sys/bus/i2c/devices/0-0028/name 2>/dev/null || echo n/a)"
