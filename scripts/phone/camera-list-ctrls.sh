#!/bin/sh
NODE=$(media-ctl -d /dev/media0 -p 2>/dev/null | awk '/imx355 6-001a/{f=1} f&&/device node name/{print $NF; exit}')
echo "sensor subdev: $NODE"
v4l2-ctl -d "$NODE" --list-ctrls 2>&1 | sed -n '1,60p'
