#!/bin/sh
echo '=== pmr735a rails'
grep -E 'pmr735a_(s2|l7)|pm8350_s1[012]|pm8350c_s1 ' /sys/kernel/debug/regulator/regulator_summary
echo
echo '=== pmr735a_s2 consumers'
grep -A4 'pmr735a_s2 ' /sys/kernel/debug/regulator/regulator_summary | head -8
