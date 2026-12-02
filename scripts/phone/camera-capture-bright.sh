#!/bin/sh
SENSOR=/dev/v4l-subdev28
echo '=== set exposure/gain'
v4l2-ctl -d $SENSOR --set-ctrl=exposure=1296,analogue_gain=960,digital_gain=1024 2>&1
v4l2-ctl -d $SENSOR --get-ctrl=exposure,analogue_gain,digital_gain 2>&1
media-ctl -d /dev/media0 -l '"msm_csiphy1":1->"msm_csid0":0[1],"msm_csid0":1->"msm_vfe0_rdi0":0[1]' 2>&1
media-ctl -d /dev/media0 -V '"imx355 6-001a":0[fmt:SRGGB10_1X10/1640x1232],"msm_csiphy1":0[fmt:SRGGB10_1X10/1640x1232],"msm_csiphy1":1[fmt:SRGGB10_1X10/1640x1232],"msm_csid0":0[fmt:SRGGB10_1X10/1640x1232],"msm_csid0":1[fmt:SRGGB10_1X10/1640x1232],"msm_vfe0_rdi0":0[fmt:SRGGB10_1X10/1640x1232]' 2>&1
rm -f /tmp/frame2.raw
timeout 15 v4l2-ctl -d /dev/video0 --set-fmt-video=width=1640,height=1232,pixelformat=pRAA --stream-mmap --stream-count=1 --stream-to=/tmp/frame2.raw 2>&1 | tail -6
ls -l /tmp/frame2.raw 2>&1
