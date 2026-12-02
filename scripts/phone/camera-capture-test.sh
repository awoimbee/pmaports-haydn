#!/bin/sh
echo '=== video0 formats'
v4l2-ctl -d /dev/video0 --list-formats-ext 2>&1 | head -40
echo '=== sensor frame sizes'
v4l2-ctl -d /dev/v4l-subdev28 --list-subdev-framesizes pad=0,code=0x3015 2>&1 | head
echo '=== try configure pipeline 1640x1232'
media-ctl -d /dev/media0 -l '"msm_csiphy1":1->"msm_csid0":0[1],"msm_csid0":1->"msm_vfe0_rdi0":0[1]' 2>&1
media-ctl -d /dev/media0 -V '"imx355 6-001a":0[fmt:SRGGB10_1X10/1640x1232],"msm_csiphy1":0[fmt:SRGGB10_1X10/1640x1232],"msm_csiphy1":1[fmt:SRGGB10_1X10/1640x1232],"msm_csid0":0[fmt:SRGGB10_1X10/1640x1232],"msm_csid0":1[fmt:SRGGB10_1X10/1640x1232],"msm_vfe0_rdi0":0[fmt:SRGGB10_1X10/1640x1232]' 2>&1
echo '=== capture 1 frame'
rm -f /tmp/frame.raw
v4l2-ctl -d /dev/video0 --set-fmt-video=width=1640,height=1232,pixelformat=GB10 --stream-mmap --stream-count=1 --stream-to=/tmp/frame.raw 2>&1 | tail -10
ls -l /tmp/frame.raw 2>&1
echo '=== dmesg tail'
dmesg | tail -15
