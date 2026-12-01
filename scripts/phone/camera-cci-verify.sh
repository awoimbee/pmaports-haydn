#!/bin/sh
echo '=== uptime'; cut -d' ' -f1 /proc/uptime
echo '=== kernel'; uname -r
echo '=== camcc/cci/clock in dmesg'
dmesg | grep -iE 'camcc|cam_cc|cci|i2c-qcom-cci|camera' | tail -30
echo '=== i2c adapters'
ls /dev/i2c-* 2>&1
for a in /sys/class/i2c-adapter/i2c-*; do
  echo "$a: $(cat $a/name 2>/dev/null)"
done 2>/dev/null | tail -20
echo '=== camcc clocks'
cat /sys/kernel/debug/clk/clk_summary 2>/dev/null | grep -i cam_cc | head -10
echo '=== cci i2c scan'
which i2cdetect || apk info -e i2c-tools
for d in /dev/i2c-*; do
  n=${d#/dev/i2c-}
  name=$(cat /sys/class/i2c-adapter/i2c-$n/name 2>/dev/null)
  case "$name" in
    *cci*|*CCI*)
      echo "--- $d ($name)"; i2cdetect -y $n 2>&1 | tail -9 ;;
  esac
done
echo '=== regulators (pm8008?)'
ls /sys/class/regulator/ | wc -l
grep -l pm8008 /sys/class/regulator/*/name 2>/dev/null | head
