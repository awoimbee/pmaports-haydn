#!/bin/sh
export XDG_RUNTIME_DIR=/run/user/10000
DBUS=unix:path=/run/user/10000/bus
echo '=== screensaver'
runuser -u user -- env XDG_RUNTIME_DIR=$XDG_RUNTIME_DIR DBUS_SESSION_BUS_ADDRESS=$DBUS \
  busctl call org.gnome.ScreenSaver /org/gnome/ScreenSaver org.gnome.ScreenSaver GetActive 2>&1
echo '=== phosh shell state (props)'
runuser -u user -- env XDG_RUNTIME_DIR=$XDG_RUNTIME_DIR DBUS_SESSION_BUS_ADDRESS=$DBUS \
  busctl introspect mobi.phosh.Shell /mobi/phosh/Shell 2>&1 | head -20
