#!/bin/sh
echo '=== all VA-ish mixer controls (case-insensitive "va")'
amixer -c 0 controls 2>/dev/null | grep -i 'va' | grep -viE 'MultiMedia|Voice|Advance|Variant' | head -30
echo
for c in 'VA DEC0 MUX' 'VA DEC1 MUX' 'VA DMIC MUX0' 'VA DMIC MUX1'; do
  echo "--- $c"
  amixer -c 0 sget "$c" 2>&1 | tail -5
done
echo
echo '=== mixer controls starting with VA_'
amixer -c 0 controls 2>/dev/null | grep "name='VA_" | head -20
