#!/bin/sh
echo "== sessions"; loginctl list-sessions --no-legend 2>&1
echo "== groups"; id user; id greetd
echo "== dev"; ls -l /dev/snd/ | head -8
getfacl /dev/snd/controlC0 2>/dev/null | head
echo "== who holds snd"; fuser -v /dev/snd/* 2>&1 | head; for p in $(ls /proc | grep -E '^[0-9]+$'); do ls -l /proc/$p/fd 2>/dev/null | grep -q /dev/snd && echo "$p $(cat /proc/$p/comm) $(stat -c %U /proc/$p)"; done
echo "== wp log (user)"; journalctl -b _UID=$(id -u user) --no-pager -o cat 2>/dev/null | grep -iE 'wireplumber|alsa|spa' | tail -8
echo "== wp log (greetd)"; journalctl -b _UID=$(id -u greetd) --no-pager -o cat 2>/dev/null | grep -iE 'alsa|ucm|profile' | tail -4
