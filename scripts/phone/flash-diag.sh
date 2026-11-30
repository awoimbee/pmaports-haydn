#!/bin/sh
echo '=== LEDs'
ls /sys/class/leds/
echo
echo '=== brightness files'
for d in /sys/class/leds/*flash*; do
  [ -e "$d" ] || continue
  echo "--- $d"
  for f in max_brightness brightness flash_brightness flash_timeout max_flash_brightness; do
    [ -e "$d/$f" ] && printf '  %-22s %s\n' "$f" "$(cat "$d/$f" 2>/dev/null)"
  done
done
echo
echo '=== driver log'
dmesg | grep -i -E 'leds-qcom-flash|flash-led|led_classdev' | tail -10
echo
echo '=== try driving it now, with errors shown'
d=$(ls -d /sys/class/leds/*flash* | head -1)
echo "  using $d"
echo 255 > "$d/brightness" && echo '  wrote 255'
sleep 1
echo "  brightness now: $(cat "$d/brightness")"
echo 0 > "$d/brightness"
