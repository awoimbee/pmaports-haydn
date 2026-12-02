#!/bin/sh
media-ctl -d /dev/media0 -l '"msm_csiphy1":1->"msm_csid0":0[1],"msm_csid0":1->"msm_vfe0_rdi0":0[1]' >/dev/null 2>&1
media-ctl -d /dev/media0 -V '"imx355 6-001a":0[fmt:SRGGB10_1X10/1640x1232],"msm_csiphy1":0[fmt:SRGGB10_1X10/1640x1232],"msm_csiphy1":1[fmt:SRGGB10_1X10/1640x1232],"msm_csid0":0[fmt:SRGGB10_1X10/1640x1232],"msm_csid0":1[fmt:SRGGB10_1X10/1640x1232],"msm_vfe0_rdi0":0[fmt:SRGGB10_1X10/1640x1232]' >/dev/null 2>&1
v4l2-ctl -d /dev/video0 --set-fmt-video=width=1640,height=1232,pixelformat=pRAA >/dev/null 2>&1
timeout 12 v4l2-ctl -d /dev/video0 --stream-mmap --stream-count=1 --stream-to=/tmp/frame.raw >/tmp/v4l.log 2>&1 &
PID=$!
sleep 3
echo '=== CSIPHY1 registers (base ac6c000)'
for off in 800 814 824 800 000 004 008 010 014 038 804 808 810; do
  a=$(printf '0x%x' $((0xac6c000 + 0x$off)))
  printf '%s = ' "$a"; devmem "$a" 2>&1
done
echo '=== CSID0 CSI2_RX_CFG0/1 (acb5300/acb5304)'
devmem 0xacb5300 2>&1
devmem 0xacb5304 2>&1
echo '=== VFE0 top? acb4000+0x? camif cfg'
devmem 0xacb4000 2>&1
wait $PID
cat /tmp/v4l.log
dmesg | tail -5
