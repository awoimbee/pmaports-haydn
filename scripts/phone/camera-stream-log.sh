#!/bin/sh
rm -f /var/log/cam.log
dmesg -w > /var/log/cam.log 2>&1 &
LOGPID=$!
sleep 1
media-ctl -d /dev/media0 -l '"msm_csiphy1":1->"msm_csid0":0[1],"msm_csid0":1->"msm_vfe0_rdi0":0[1]' >/dev/null 2>&1
media-ctl -d /dev/media0 -V '"imx355 6-001a":0[fmt:SRGGB10_1X10/1640x1232],"msm_csiphy1":0[fmt:SRGGB10_1X10/1640x1232],"msm_csiphy1":1[fmt:SRGGB10_1X10/1640x1232],"msm_csid0":0[fmt:SRGGB10_1X10/1640x1232],"msm_csid0":1[fmt:SRGGB10_1X10/1640x1232],"msm_vfe0_rdi0":0[fmt:SRGGB10_1X10/1640x1232]' >/dev/null 2>&1
v4l2-ctl -d /dev/video0 --set-fmt-video=width=1640,height=1232,pixelformat=pRAA >/dev/null 2>&1
echo "starting stream at $(date)"
timeout 8 v4l2-ctl -d /dev/video0 --stream-mmap --stream-count=1 --stream-to=/tmp/frame.raw 2>&1 | tail -3
echo "stream returned at $(date)"
sleep 1
kill $LOGPID 2>/dev/null
echo '=== last log'
tail -30 /var/log/cam.log
