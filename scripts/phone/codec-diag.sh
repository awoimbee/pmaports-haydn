#!/bin/sh
dmesg | grep -iE 'wcd938|micbias|mbhc|tx_macro|va_macro|3220000|3370000|asoc|snd-' | head -40
echo '=== power states'
for d in 3220000.codec 3370000.codec audio-codec; do echo "$d: $(cat /sys/bus/platform/devices/$d/power/runtime_status 2>&1)"; done
echo '=== txmacro pinctrl'
grep -A2 'device: 3220000.codec current state' /sys/kernel/debug/pinctrl/pinctrl-handles 2>/dev/null | head -6
