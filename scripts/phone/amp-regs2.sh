#!/bin/sh
f=/sys/kernel/debug/regmap/1-0040/registers
echo '=== head'
head -5 "$f" 2>&1
echo '=== grep 2014 / 10010 / 2c04'
grep -iE '2014|10010|2c04|2018' "$f" 2>&1 | head -10
echo '=== amixer amp controls'
amixer -c 0 controls 2>/dev/null | grep -iE 'DSP|AMP|Boost' | head -20
