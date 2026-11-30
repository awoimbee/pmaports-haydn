#!/bin/sh
echo '=== phrog-greetd-session'
file /usr/libexec/phrog-greetd-session 2>/dev/null
sed -n '1,80p' /usr/libexec/phrog-greetd-session 2>/dev/null
echo '=== phrog autostart'
ls -l /etc/phrog/autostart 2>/dev/null
cat /etc/phrog/autostart/* 2>/dev/null | head -60
