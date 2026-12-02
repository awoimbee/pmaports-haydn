#!/bin/sh
for f in /sys/class/drm/card0-DSI-1/dpms /sys/class/drm/card0-DSI-1/enabled /sys/class/drm/card0-DSI-1/status; do
  printf '%s: ' "$f"; cat "$f" 2>&1
done
printf 'backlight: '; cat /sys/class/backlight/ae94000.dsi.0/brightness 2>&1
printf 'bl_power: '; cat /sys/class/backlight/ae94000.dsi.0/bl_power 2>&1
echo '=== props'
sh /tmp/sensor-props.sh
