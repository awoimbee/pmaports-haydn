#!/bin/sh
echo '=== hci0'
ls /sys/class/bluetooth/
for d in /sys/class/bluetooth/*; do
  echo "$d: $(cat $d/name 2>/dev/null) addr=$(cat $d/address 2>/dev/null) type=$(cat $d/type 2>/dev/null)"
done
echo
echo '=== userspace tools'
for t in bluetoothctl btmgmt hciconfig hcitool; do printf '%s: ' $t; command -v $t || echo no; done
echo
echo '=== bring hci0 up'
if command -v btmgmt >/dev/null; then
  btmgmt -i 0 power on 2>&1 | head -5
  btmgmt -i 0 info 2>&1 | head -12
elif command -v bluetoothctl >/dev/null; then
  bluetoothctl list 2>&1 | head -5
fi
echo
echo '=== dmesg tail'
dmesg | grep -i -E 'hci0|bluetooth' | tail -6
