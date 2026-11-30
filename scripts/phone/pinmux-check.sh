#!/bin/sh
echo '=== pinmux grp'
cat /sys/kernel/debug/pinctrl/*/pinmux-pins 2>/dev/null | grep -E 'pin (120|121|122|123|124|125|126|128) ' | head -12
echo '=== gpio state'
cat /sys/kernel/debug/gpio 2>/dev/null | grep -E 'gpio(120|121|122|123|124|125|126|128)' | head -12
echo
echo '=== play + fast sample'
amixer -c 0 cset "name='TERT_MI2S_RX Audio Mixer MultiMedia1'" 1 >/dev/null 2>&1
aplay -D hw:0,0 -q /tmp/t3.wav >/dev/null 2>&1 &
sleep 0.35
grep -iE '0002014:|0010010:|0014000:' /sys/kernel/debug/regmap/1-0041/registers | head -3
cat /sys/kernel/debug/pinctrl/*/pinmux-pins 2>/dev/null | grep -E 'pin (120|121|122|124) '
wait
amixer -c 0 cset "name='TERT_MI2S_RX Audio Mixer MultiMedia1'" 0 >/dev/null 2>&1
