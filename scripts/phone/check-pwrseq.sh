#!/bin/sh
echo '=== pwrseq debugfs contents'
find /sys/kernel/debug/pwrseq -maxdepth 2 2>/dev/null | head -20
for f in $(find /sys/kernel/debug/pwrseq -maxdepth 2 -type f 2>/dev/null); do echo "--- $f"; cat "$f" 2>/dev/null | head -5; done
echo
echo '=== pinctrl debugfs'
ls /sys/kernel/debug/pinctrl/ 2>&1
echo
echo '=== pinconf for gpio64/65/153'
for d in /sys/kernel/debug/pinctrl/*/; do
  echo "-- $d"
  [ -f "$d/pinconf-pins" ] && grep -E 'pin 64|pin 65|pin 153' "$d/pinconf-pins"
done 2>/dev/null | head -20
echo
echo '=== gpio debugfs file?'
ls -l /sys/kernel/debug/gpio 2>&1
head -5 /sys/kernel/debug/gpio 2>/dev/null
echo
echo '=== wcn6855-pmu pwrseq state'
ls -l /sys/bus/platform/devices/wcn6855-pmu/pwrseq.0/ 2>&1 | head
cat /sys/bus/platform/devices/wcn6855-pmu/pwrseq.0/uevent 2>/dev/null
echo
echo '=== wcd938x bound?'
dmesg | grep -i -E 'wcd938|wsa-macro|rx-macro|tx-macro|va-macro|soundwire|snd' | tail -20
