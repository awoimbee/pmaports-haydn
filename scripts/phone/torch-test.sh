#!/bin/sh
d=/sys/class/leds/white:flash-0
echo '=== attributes'
ls "$d"
echo
for f in "$d"/*; do
  [ -f "$f" ] || continue
  printf '%-28s %s\n' "$(basename "$f")" "$(cat "$f" 2>/dev/null)"
done
echo
echo '=== torch test: 128/255 for 3 seconds'
echo 128 > "$d/brightness" 2>&1 && echo '  brightness=128 written'
sleep 3
echo 0 > "$d/brightness" 2>&1 && echo '  brightness=0 written (off)'
echo
echo '=== done'
