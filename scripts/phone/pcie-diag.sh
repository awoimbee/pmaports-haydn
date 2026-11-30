#!/bin/sh
echo '=== full pcie/phy boot log'
dmesg | grep -i -E 'pcie|qmp|phy@1c06|1c06000|dwc' 
echo
echo '=== platform drivers bound'
for d in 1c00000.pcie 1c06000.phy; do
  p=/sys/bus/platform/devices/$d
  echo "--- $d"
  if [ -e "$p/driver" ]; then echo "  driver: $(basename $(readlink -f $p/driver))"; else echo "  NO DRIVER"; fi
done
echo
echo '=== phy class'
ls /sys/class/phy/ 2>/dev/null
echo
echo '=== pcie clocks'
grep -i 'pcie' /sys/kernel/debug/clk/clk_summary | head -20
echo
echo '=== pwrseq wlan'
cat /sys/kernel/debug/pwrseq 2>/dev/null | sed -n '/wlan-enable/,$p' | head -12
echo
echo '=== gpio state'
grep -E 'gpio(64|65|94|95|96|153) ' /sys/kernel/debug/gpio
echo
echo '=== regulator consumers on the wcn rails'
grep -E 'pm8350_s1[012]|pm8350c_s1 ' /sys/kernel/debug/regulator/regulator_summary | head -12
echo
echo '=== wcn PMU child regulators state'
ls /sys/class/regulator/ | while read r; do
  n=$(cat /sys/class/regulator/$r/name 2>/dev/null)
  case "$n" in vreg_pmu_*) echo "  $n: $(cat /sys/class/regulator/$r/state 2>/dev/null)";; esac
done
