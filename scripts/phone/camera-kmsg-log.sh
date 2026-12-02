#!/bin/sh
LOG=/home/user/cam.log
rm -f "$LOG"
(
  cat /dev/kmsg | while IFS= read -r l; do
    printf '%s\n' "$l" >> "$LOG"
  done
) &
LOGGER=$!
sleep 1
echo "logger started" > /home/user/cam-status
media-ctl -d /dev/media0 -l '"msm_csiphy1":1->"msm_csid0":0[1],"msm_csid0":1->"msm_vfe0_rdi0":0[1]' >/dev/null 2>&1
media-ctl -d /dev/media0 -V '"imx355 6-001a":0[fmt:SRGGB10_1X10/1640x1232],"msm_csiphy1":0[fmt:SRGGB10_1X10/1640x1232],"msm_csiphy1":1[fmt:SRGGB10_1X10/1640x1232],"msm_csid0":0[fmt:SRGGB10_1X10/1640x1232],"msm_csid0":1[fmt:SRGGB10_1X10/1640x1232],"msm_vfe0_rdi0":0[fmt:SRGGB10_1X10/1640x1232]' >/dev/null 2>&1
v4l2-ctl -d /dev/video0 --set-fmt-video=width=1640,height=1232,pixelformat=pRAA >/dev/null 2>&1
echo "stream start" >> /home/user/cam-status
timeout 8 v4l2-ctl -d /dev/video0 --stream-mmap --stream-count=1 --stream-to=/tmp/frame.raw 2>&1 | tail -2
echo "stream end rc=$?" >> /home/user/cam-status
ls -l /tmp/frame.raw >> /home/user/cam-status 2>&1
sleep 2
kill $LOGGER 2>/dev/null
tail -30 "$LOG"
