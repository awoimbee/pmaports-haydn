#!/bin/sh
echo '=== irq before'
grep -iE 'csiphy1|csid0|vfe0|cci' /proc/interrupts
media-ctl -d /dev/media0 -l '"msm_csiphy1":1->"msm_csid0":0[1],"msm_csid0":1->"msm_vfe0_rdi0":0[1]' >/dev/null 2>&1
media-ctl -d /dev/media0 -V '"imx355 6-001a":0[fmt:SRGGB10_1X10/1640x1232],"msm_csiphy1":0[fmt:SRGGB10_1X10/1640x1232],"msm_csiphy1":1[fmt:SRGGB10_1X10/1640x1232],"msm_csid0":0[fmt:SRGGB10_1X10/1640x1232],"msm_csid0":1[fmt:SRGGB10_1X10/1640x1232],"msm_vfe0_rdi0":0[fmt:SRGGB10_1X10/1640x1232]' >/dev/null 2>&1
v4l2-ctl -d /dev/video0 --set-fmt-video=width=1640,height=1232,pixelformat=pRAA >/dev/null 2>&1
timeout 12 v4l2-ctl -d /dev/video0 --stream-mmap --stream-count=1 --stream-to=/tmp/frame.raw >/tmp/v4l.log 2>&1 &
PID=$!
sleep 3
echo '=== sensor reg 0x0100 / 0x0101 while streaming'
i2ctransfer -y -f 6 w2@0x1a 0x01 0x00 r1 2>&1
i2ctransfer -y -f 6 w2@0x1a 0x01 0x01 r1 2>&1
echo '=== irq during'
grep -iE 'csiphy1|csid0|vfe0|cci' /proc/interrupts
wait $PID
echo '=== irq after'
grep -iE 'csiphy1|csid0|vfe0|cci' /proc/interrupts
cat /tmp/v4l.log
