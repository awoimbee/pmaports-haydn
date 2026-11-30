#!/bin/sh
echo '=== regulator summary (relevant rails)'
grep -E 'pm8350_s1[012]|pm8350c_s1|pmr735a_l7|vreg_pmu|regulator' /sys/kernel/debug/regulator/regulator_summary 2>/dev/null | head -40
echo
echo '=== wlan/bt gpio state'
cat /sys/kernel/debug/gpio 2>/dev/null | grep -E 'gpio-64|gpio-65|gpio-153|gpio-94|gpio-96' 
echo
echo '=== modem boot attempts'
dmesg | grep -i -E 'powering up modem|Booting fw image.*modem|modem.*fail|mpss' | head -10
echo
echo '=== slpi handover first occurrence'
dmesg | grep -n 'Handover signaled' | head -2
dmesg | grep -i -E 'slpi|5c00000' | head -12
echo
echo '=== fastrpc'
ls /dev/fastrpc* 2>&1 | head -3
dmesg | grep -i fastrpc | tail -5
