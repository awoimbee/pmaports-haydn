#!/bin/sh
echo '=== cards'
cat /proc/asound/cards
echo
echo '=== dmesg lp macro probe'
dmesg | grep -iE 'va-macro|vamacro|lpass-va|tx-macro|rx-macro|wsa-macro|bolero|codec' | head -40
echo
echo '=== platform devices'
ls /sys/bus/platform/devices | grep -iE 'macro|sound|codec'
echo
echo '=== component list'
cat /sys/kernel/debug/asoc/components 2>/dev/null | head -40
echo
echo '=== card component tree'
cat /sys/kernel/debug/asoc/cards/*/dapm/* 2>/dev/null | head -5
echo
echo '=== all controls mentioning ADC'
amixer -c 0 controls 2>/dev/null | grep -i adc | head -20
