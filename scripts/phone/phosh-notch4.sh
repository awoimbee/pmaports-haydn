#!/bin/sh
echo '=== schema notch keys'
grep -i -B3 -A10 'notch\|cutout' /usr/share/glib-2.0/schemas/mobi.phosh.shell.gschema.xml 2>/dev/null | head -40
echo '=== phoc.ini'
cat /usr/share/phosh/phoc.ini 2>/dev/null
echo '=== libgnome-desktop cutout strings'
for f in /usr/lib/libgnome-desktop*.so*; do
  echo "--- $f"
  strings "$f" 2>/dev/null | grep -iE 'cutout|notch|panel' | head -12
done
echo '=== hwdb/udev cutout'
grep -rli 'cutout\|notch' /usr/lib/udev /etc/udev /usr/lib/hwdb.d /etc 2>/dev/null | head
echo '=== sysfs drm panel files'
ls /sys/class/drm/card0-DSI-1/ 2>/dev/null | head -20
