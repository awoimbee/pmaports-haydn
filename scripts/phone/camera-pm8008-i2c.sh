#!/bin/sh
echo '=== i2cdetect -y 2 (full)'
i2cdetect -y 2 2>&1
echo '=== i2cget 0x42 (fsa4480, known device)'
i2cget -y -f 2 0x42 0x00 2>&1
echo '=== i2cget 0x8'
for reg in 0x00 0x900; do
  printf '0x8 reg %s -> ' "$reg"; i2cget -y -f 2 0x8 "$reg" w 2>&1
done
echo '=== i2cget 0x9'
for reg in 0x4000 0x4100 0x4500 0x4600; do
  printf '0x9 reg %s -> ' "$reg"; i2cget -y -f 2 0x9 "$reg" w 2>&1
done
echo '=== gpio 33 (TLMM) via debugfs'
grep -iE 'gpio-33|gpio33' /sys/kernel/debug/gpio 2>&1 | head
echo '=== try /sys/class/gpio'
ls /sys/class/gpio 2>&1
echo '=== dmeg i2c/geni'
dmesg | grep -iE 'geni|i2c.*a94000|i2c_geni' | tail -10
