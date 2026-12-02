#!/bin/sh
echo '=== i2c adapters and their DT nodes'
for a in /sys/class/i2c-adapter/i2c-*; do
  n=${a##*-}
  name=$(cat "$a/name" 2>/dev/null)
  node=$(readlink -f "$a/of_node" 2>/dev/null)
  echo "i2c-$n  $name  $node"
done
echo '=== geni bus scan for pm8008 (0x8/0x9)'
for a in /sys/class/i2c-adapter/i2c-*; do
  n=${a##*-}
  name=$(cat "$a/name" 2>/dev/null)
  case "$name" in
    Geni-I2C)
      node=$(readlink -f "$a/of_node" 2>/dev/null)
      echo "--- i2c-$n $node"
      i2cdetect -y "$n" 2>&1 | tail -9 ;;
  esac
done
echo '=== pm8008 gpio33 state'
gpioinfo 2>/dev/null | grep -i 'gpio33\|pm8008' | head
echo '=== dmesg pm8008'
dmesg | grep -iE 'pm8008|i2c.*0x?9|ENXIO' | tail -20
echo '=== regulators named pm8008'
for r in /sys/class/regulator/*/name; do n=$(cat "$r"); case "$n" in *pm8008*) echo "$r=$n";; esac; done
