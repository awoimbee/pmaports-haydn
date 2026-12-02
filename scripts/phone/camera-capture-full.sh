#!/bin/sh
SENSOR=/dev/v4l-subdev28
v4l2-ctl -d $SENSOR --set-ctrl=exposure=1296,analogue_gain=960,digital_gain=1024 2>&1
media-ctl -d /dev/media0 -l '"msm_csiphy1":1->"msm_csid0":0[1],"msm_csid0":1->"msm_vfe0_rdi0":0[1]' 2>&1
media-ctl -d /dev/media0 -V '"imx355 6-001a":0[fmt:SRGGB10_1X10/3280x2464],"msm_csiphy1":0[fmt:SRGGB10_1X10/3280x2464],"msm_csiphy1":1[fmt:SRGGB10_1X10/3280x2464],"msm_csid0":0[fmt:SRGGB10_1X10/3280x2464],"msm_csid0":1[fmt:SRGGB10_1X10/3280x2464],"msm_vfe0_rdi0":0[fmt:SRGGB10_1X10/3280x2464]' 2>&1
rm -f /tmp/frame_full.raw
timeout 20 v4l2-ctl -d /dev/video0 --set-fmt-video=width=3280,height=2464,pixelformat=pRAA --stream-mmap --stream-count=1 --stream-to=/tmp/frame_full.raw 2>&1 | tail -6
ls -l /tmp/frame_full.raw 2>&1
v4l2-ctl -d /dev/video0 --get-fmt-video 2>&1 | grep -iE 'width|bytes per line|size image'