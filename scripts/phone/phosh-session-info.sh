#!/bin/sh
echo '=== phosh units'
systemctl list-units --all 2>/dev/null | grep -iE 'phosh|phoc|greetd|tinydm' | head
echo '=== session'
loginctl list-sessions 2>/dev/null | head
echo '=== greetd/tinydm config'
cat /etc/greetd/* 2>/dev/null | head -20
ls /etc/tinydm 2>/dev/null
cat /etc/environment 2>/dev/null
ls /etc/environment.d 2>/dev/null
echo '=== phosh-session desktop'
cat /usr/share/wayland-sessions/*.desktop 2>/dev/null | head -12
echo '=== libgmobile version'
apk info -v libgmobile 2>/dev/null | head -2
