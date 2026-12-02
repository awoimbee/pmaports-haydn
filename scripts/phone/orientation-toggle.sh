#!/bin/sh
export XDG_RUNTIME_DIR=/run/user/10000
DBUS=unix:path=/run/user/10000/bus
runuser -u user -- env XDG_RUNTIME_DIR=$XDG_RUNTIME_DIR DBUS_SESSION_BUS_ADDRESS=$DBUS \
  gsettings set org.gnome.settings-daemon.peripherals.touchscreen orientation-lock true
sleep 1
runuser -u user -- env XDG_RUNTIME_DIR=$XDG_RUNTIME_DIR DBUS_SESSION_BUS_ADDRESS=$DBUS \
  gsettings set org.gnome.settings-daemon.peripherals.touchscreen orientation-lock false
sleep 2
echo '=== props after toggle'
sh /tmp/sensor-props.sh
echo '=== accel'
timeout 5 ssccli --sensor accelerometer --timeout 3 2>&1 | tail -1
