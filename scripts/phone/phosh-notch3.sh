#!/bin/sh
echo '=== strings notch/cutout in phoc/phrog/phosh libs'
for f in /usr/bin/phoc /usr/bin/phrog /usr/bin/phosh-session /usr/lib/libphosh*.so*; do
  [ -e "$f" ] || continue
  echo "--- $f"
  strings "$f" 2>/dev/null | grep -iE 'notch|cutout|safe.area|display.cut' | head -8
done
echo '=== schema xml notch'
grep -rli 'notch\|cutout' /usr/share/glib-2.0/schemas/ 2>/dev/null | head
echo '=== config files'
ls -l /etc/phosh /etc/phoc ~/.config/phosh 2>/dev/null
find /usr/share -maxdepth 3 -iname '*phoc*' 2>/dev/null | head
echo '=== phoc help'
phoc --help 2>&1 | head -30
