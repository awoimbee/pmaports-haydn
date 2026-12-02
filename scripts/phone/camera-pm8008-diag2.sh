#!/bin/sh
echo '=== i2c devices'
for d in /sys/bus/i2c/devices/i2c-*; do
  n=${d##*i2c-}
  node=$(readlink -f "$d/of_node" 2>/dev/null)
  echo "i2c-$n  $(cat $d/name 2>/dev/null)  $node"
done
echo '=== scan all geni buses'
for d in /sys/bus/i2c/devices/i2c-*; do
  n=${d##*i2c-}
  name=$(cat "$d/name" 2>/dev/null)
  [ "$name" = "Geni-I2C" ] || continue
  node=$(readlink -f "$d/of_node" 2>/dev/null)
  echo "--- i2c-$n $node"
  i2cdetect -y "$n" 2>&1 | tail -9
done
echo '=== gpio33'
cat /sys/kernel/debug/gpio 2>/dev/null | grep -iE 'gpio-33|pm8008' | head
echo '=== dmesg pm8008 only'
dmesg | grep -iE 'pm8008'
