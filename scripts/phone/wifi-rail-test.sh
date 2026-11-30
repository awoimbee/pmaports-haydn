#!/bin/sh
# Runtime test: apply the vendor's WLAN rail voltages, then re-run the endpoint
# power-on + link training.  If the SoC dies, the next boot is back to the safe
# DT voltages (the module parameter defaults to 0), so no recovery is needed.
P=/sys/module/pwrseq_qcom_wcn/parameters/force_wcn_rails
d=/sys/kernel/debug/1c00000.pcie

echo '=== rails BEFORE (should be the DT minimums: 752 / 1224 / 1800 / 500)'
grep -E 'pm8350_s1[012]|pm8350c_s1 |pmr735a_s2 ' /sys/kernel/debug/regulator/regulator_summary

echo
echo '=== switch: force vendor WLAN rail voltages'
echo 1 > $P 2>&1 || echo "cannot write $P"
cat $P

echo
echo '=== state before'
cat $d/state 2>&1

echo
echo '=== flush caches, then power-cycle endpoint + retrain'
sync
echo 1 > $d/retrain 2>&1 || echo 'retrain write failed'

echo
echo '=== rails AFTER'
grep -E 'pm8350_s1[012]|pm8350c_s1 |pmr735a_s2 ' /sys/kernel/debug/regulator/regulator_summary

echo
echo '=== state after'
cat $d/state 2>&1

echo
echo '=== pci devices'
ls /sys/bus/pci/devices/
echo
dmesg | grep -E 'pwrseq|diag:|pcie|vdd' | tail -16
