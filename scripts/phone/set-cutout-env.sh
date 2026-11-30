#!/bin/sh
echo '=== greetd config'
cat /etc/greetd/config.toml 2>/dev/null
echo '=== current env of phosh process'
PID=$(pgrep -f 'phosh-session|phosh|phrog' | head -1)
echo "pid $PID"
tr '\0' '\n' < /proc/$PID/environ 2>/dev/null | grep -iE 'GMOBILE|WAYLAND|XDG_CURRENT' | head
echo '=== add env override'
grep -q GMOBILE_DT_COMPATIBLES /etc/environment || echo 'GMOBILE_DT_COMPATIBLES=xiaomi,sweet' >> /etc/environment
cat /etc/environment
