#!/bin/sh
echo '=== libphosh cutout-related strings with paths'
strings /usr/lib/libphosh-0.45.so.0 | grep -iE 'cutout|notch|display.panel|\.json|/usr/share' | head -40
echo '=== phoc cutout strings with paths'
strings /usr/bin/phoc | grep -iE 'cutout|notch|\.json|/usr/share|/sys/' | head -40
echo '=== files named cutout'
find /usr/share /etc /var/lib -iname '*cutout*' -o -iname '*notch*' 2>/dev/null | head
echo '=== phosh data dir'
find /usr/share/phosh -maxdepth 2 2>/dev/null | head -20
