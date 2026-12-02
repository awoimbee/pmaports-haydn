#!/bin/sh
media-ctl -d /dev/media0 -p 2>/dev/null | grep -B2 -A2 'imx355'
echo '=== devices'
ls /dev/v4l-subdev* | tail -5
echo '=== ctrls on 28'
v4l2-ctl -d /dev/v4l-subdev28 --list-ctrls 2>&1 | head -40
echo '=== ctrls on 2'
v4l2-ctl -d /dev/v4l-subdev2 --list-ctrls 2>&1 | head -40
