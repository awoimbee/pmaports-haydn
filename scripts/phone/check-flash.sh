#!/bin/sh
echo '=== LEDs present'
ls /sys/class/leds/ 2>&1
echo
echo '=== flash LED driver log'
dmesg | grep -i -E 'leds-qcom-flash|flash-led|led.*flash' | tail -10
echo
for d in /sys/class/leds/*flash*; do
  [ -e "$d" ] || continue
  echo "--- $(basename "$d")"
  for f in max_brightness brightness flash_max_timeout flash_max_brightness; do
    [ -e "$d/$f" ] && printf '    %-22s %s\n' "$f" "$(cat "$d/$f" 2>/dev/null)"
  done
done
