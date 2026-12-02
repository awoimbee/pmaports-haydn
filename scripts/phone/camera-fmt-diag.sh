#!/bin/sh
echo '=== get video0 fmt after set'
v4l2-ctl -d /dev/video0 --set-fmt-video=width=1640,height=1232,pixelformat=pGAA 2>&1
v4l2-ctl -d /dev/video0 --get-fmt-video 2>&1
echo '=== vfe0_rdi0 pad fmt'
media-ctl -d /dev/media0 -p 2>&1 | sed -n '/entity 49:/,/entity 52:/p'
echo '=== link video0'
media-ctl -d /dev/media0 -p 2>&1 | sed -n '/entity 52:/,/entity 58:/p'
echo '=== dynamic debug'
ls /sys/kernel/debug/dynamic_debug/control 2>&1
