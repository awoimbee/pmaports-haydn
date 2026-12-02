#!/bin/sh
id user
ls -l /run/user/ 2>&1
loginctl list-sessions 2>&1
pgrep -a wireplumber | head
PID=$(pgrep -o wireplumber)
echo "pid=$PID"
tr '\0' '\n' < /proc/$PID/environ 2>/dev/null | grep -E 'XDG_RUNTIME_DIR|DBUS_SESSION|WAYLAND|DISPLAY' | head
