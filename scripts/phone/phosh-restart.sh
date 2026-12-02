#!/bin/sh
runuser -u user -- env XDG_RUNTIME_DIR=/run/user/10000 DBUS_SESSION_BUS_ADDRESS=unix:path=/run/user/10000/bus \
  systemctl --user restart mobi.phosh.Shell.service
sleep 6
echo '=== units'
runuser -u user -- env XDG_RUNTIME_DIR=/run/user/10000 DBUS_SESSION_BUS_ADDRESS=unix:path=/run/user/10000/bus \
  systemctl --user is-active mobi.phosh.Shell.service
echo '=== props'
sh /tmp/sensor-props.sh
