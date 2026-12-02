#!/bin/sh
echo '=== card'
cat /proc/asound/cards
echo '=== ucm files'
apk info -e alsa-ucm-conf-xiaomi-haydn 2>&1
find /usr/share/alsa/ucm2 -iname '*Mi*11i*' -o -iname '*Xiaomi*' 2>/dev/null | head
ls -l /usr/share/alsa/ucm2/Xiaomi/Mi11i/ 2>&1 | head
echo '=== ucm top conf'
grep -rn 'Xiaomi' /usr/share/alsa/ucm2/ucm.conf 2>/dev/null | head
echo '=== pipewire/wpctl'
systemctl --user --no-pager status wireplumber 2>&1 | head -6
systemctl --user --no-pager status pipewire 2>&1 | head -5
echo '=== wpctl status'
(sudo -u user XDG_RUNTIME_DIR=/run/user/$(id -u user) wpctl status 2>&1 | head -40) || true
echo '=== pactl cards'
(sudo -u user XDG_RUNTIME_DIR=/run/user/$(id -u user) pactl list short cards 2>&1) || true
echo '=== journal wireplumber'
journalctl --user -u wireplumber --no-pager -n 25 2>&1 | tail -20
