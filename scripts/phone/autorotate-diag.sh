#!/bin/sh
echo '=== phosh/phoc versions'
phosh --version 2>&1 | head -2
phoc --version 2>&1 | head -2
echo '=== user session'
loginctl list-sessions --no-pager 2>&1
echo '=== orientation lock'
export XDG_RUNTIME_DIR=/run/user/10000
runuser -u user -- env XDG_RUNTIME_DIR=$XDG_RUNTIME_DIR gsettings get org.gnome.settings-daemon.peripherals.touchscreen orientation-lock 2>&1
echo '=== user journal orientation/sensor'
journalctl --user -b --no-pager -o cat 2>/dev/null | grep -iE 'orient|acceler|sensor|rotate' | tail -20
echo '=== who claims / proxy state'
busctl status net.hadess.SensorProxy 2>&1 | head -8
echo '=== phosh packages'
apk info -e phosh phoc iio-sensor-proxy 2>&1
