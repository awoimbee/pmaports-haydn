#!/bin/sh
echo '=== uname'; uname -a
echo '=== modules'; lsmod | head -30
echo '=== display / backlight'
ls /sys/class/backlight/ 2>&1
echo '=== drm status'; for c in /sys/class/drm/card*/status; do echo "$c: $(cat $c 2>/dev/null)"; done
echo '=== media'; ls /dev/media* /dev/video* 2>&1 | head
echo '=== sensors'; systemctl is-active iio-sensor-proxy 2>&1; timeout 5 ssccli --sensor accelerometer --timeout 3 2>&1 | tail -1
echo '=== audio card'; export XDG_RUNTIME_DIR=/run/user/10000; runuser -u user -- env XDG_RUNTIME_DIR=$XDG_RUNTIME_DIR pactl list short cards 2>&1 | head -2
