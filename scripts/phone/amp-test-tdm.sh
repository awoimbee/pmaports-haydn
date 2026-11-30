#!/bin/sh
echo '=== TDM mixer controls'
amixer -c 0 controls 2>/dev/null | grep -iE 'TDM.*MultiMedia|MultiMedia.*TDM' | head
echo
echo '=== play via tertiary TDM'
dmesg -C
CTL=$(amixer -c 0 controls 2>/dev/null | grep -oE "name='[^']*TDM[^']*Audio Mixer MultiMedia1'" | head -1 | sed "s/name='//;s/'$//")
echo "control: $CTL"
[ -n "$CTL" ] && amixer -c 0 cset "name='$CTL'" 1 >/dev/null 2>&1
aplay -D hw:0,0 -q /tmp/t3.wav 2>&1 | tail -1
[ -n "$CTL" ] && amixer -c 0 cset "name='$CTL'" 0 >/dev/null 2>&1
echo
echo '=== dmesg'
dmesg | grep -iE 'cs35l41|asoc|soundwire|DBG3|TDM' | tail -15
echo
echo '=== amp rails after'
grep -A2 -E 'pm8350c_l6|pm8350c_l7' /sys/kernel/debug/regulator/regulator_summary 2>/dev/null | head -12
