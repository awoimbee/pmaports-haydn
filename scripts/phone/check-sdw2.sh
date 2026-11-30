#!/bin/sh
echo '=== slave status'
for s in /sys/bus/soundwire/devices/sdw:*; do
  echo "$(basename $s): status=$(cat $s/status 2>/dev/null)"
done
echo
echo '=== masters'
for m in /sys/bus/soundwire/devices/sdw-master-*; do
  echo "--- $(basename $m)"
  ls $m 2>/dev/null | head -6
done
echo
echo '=== LPASS platform devices + drivers'
for d in /sys/bus/platform/devices/*.codec /sys/bus/platform/devices/*soundwire* /sys/bus/platform/devices/33c0000.pinctrl; do
  [ -e "$d" ] || continue
  drv=$(readlink -f "$d/driver" 2>/dev/null | xargs -r basename)
  echo "$(basename $d) -> ${drv:-<none>}"
done
echo
echo '=== clock enable failures'
dmesg | grep -i -E 'clk|clock' | grep -i -E 'fail|error|-110' | tail -8
echo
echo '=== tx macro / q6afe in dmesg'
dmesg | grep -i -E 'tx_macro|rx_macro|va_macro|wsa_macro|q6afe|lpass' | tail -12
