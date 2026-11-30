#!/bin/sh
echo '=== rails at boot (must still be the DT minimums)'
grep -E 'pm8350_s1[012]|pm8350c_s1 |pmr735a_s2 ' /sys/kernel/debug/regulator/regulator_summary
echo
echo '=== module parameter'
P=/sys/module/pwrseq_qcom_wcn/parameters/force_wcn_rails
ls -l $P 2>&1
echo -n 'value: '; cat $P 2>&1
echo
echo '=== pwrseq'
cat /sys/kernel/debug/pwrseq | sed -n '/wlan-enable/,$p' | head -6
echo
echo '=== pcie diag'
cat /sys/kernel/debug/1c00000.pcie/state 2>&1
echo
echo '=== overall health'
echo "battery: $(cat /sys/class/power_supply/qcom-battmgr-bat/capacity)% $(cat /sys/class/power_supply/qcom-battmgr-bat/status)"
echo "soundcard: $(cat /proc/asound/cards | grep -c '^ *[0-9]')  bt: $(ls /sys/class/bluetooth/)"
echo "adsp/slpi: $(cat /sys/class/remoteproc/remoteproc0/state)/$(cat /sys/class/remoteproc/remoteproc2/state)"
