#!/bin/sh
echo 'file camss-video.c +p' > /sys/kernel/debug/dynamic_debug/control
echo 'file camss-vfe*.c +p' >> /sys/kernel/debug/dynamic_debug/control 2>/dev/null
media-ctl -d /dev/media0 -l '"msm_csiphy1":1->"msm_csid0":0[1],"msm_csid0":1->"msm_vfe0_rdi0":0[1]' 2>&1
media-ctl -d /dev/media0 -V '"imx355 6-001a":0[fmt:SRGGB10_1X10/1640x1232],"msm_csiphy1":0[fmt:SRGGB10_1X10/1640x1232],"msm_csiphy1":1[fmt:SRGGB10_1X10/1640x1232],"msm_csid0":0[fmt:SRGGB10_1X10/1640x1232],"msm_csid0":1[fmt:SRGGB10_1X10/1640x1232],"msm_vfe0_rdi0":0[fmt:SRGGB10_1X10/1640x1232]' 2>&1
dmesg -C
timeout 10 v4l2-ctl -d /dev/video0 --set-fmt-video=width=1640,height=1232,pixelformat=pGAA --stream-mmap --stream-count=1 --stream-to=/tmp/frame.raw 2>&1 | tail -5
echo '=== dmesg'; dmesg | tail -40
