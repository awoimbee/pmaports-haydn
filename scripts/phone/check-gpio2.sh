#!/bin/sh
echo '=== gpiochips'
grep -E '^gpiochip' /sys/kernel/debug/gpio
echo
echo '=== TLMM gpio 62-66, 94-96, 153'
grep -E 'gpio(6[2-6]|9[4-6]|15[0-9]) :' /sys/kernel/debug/gpio
echo
echo '=== full TLMM section around gpio64/65'
awk '/f100000.pinctrl/{f=1} f' /sys/kernel/debug/gpio | grep -E 'gpio6[0-9]|gpio15[0-9]' | head
echo
echo '=== pwrseq units (again)'
cat /sys/kernel/debug/pwrseq
