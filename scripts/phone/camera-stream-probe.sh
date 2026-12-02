#!/bin/sh
media-ctl -d /dev/media0 -l '"msm_csiphy1":1->"msm_csid0":0[1],"msm_csid0":1->"msm_vfe0_rdi0":0[1]' 2>&1
media-ctl -d /dev/media0 -V '"imx355 6-001a":0[fmt:SRGGB10_1X10/1640x1232],"msm_csiphy1":0[fmt:SRGGB10_1X10/1640x1232],"msm_csiphy1":1[fmt:SRGGB10_1X10/1640x1232],"msm_csid0":0[fmt:SRGGB10_1X10/1640x1232],"msm_csid0":1[fmt:SRGGB10_1X10/1640x1232],"msm_vfe0_rdi0":0[fmt:SRGGB10_1X10/1640x1232]' 2>&1
v4l2-ctl -d /dev/video0 --set-fmt-video=width=1640,height=1232,pixelformat=pRAA >/dev/null 2>&1
timeout 20 v4l2-ctl -d /dev/video0 --stream-mmap --stream-count=1 --stream-to=/tmp/frame.raw >/tmp/v4l.log 2>&1 &
PID=$!
sleep 3
echo '=== gpio103 (mclk3) / gpio117 (reset)'
grep -E 'gpio-?103|gpio-?117' /sys/kernel/debug/gpio 2>&1
echo '=== clocks'
awk '/cam_cc_mclk3_clk |cam_cc_csiphy1_clk |cam_cc_csi1phytimer_clk |cam_cc_ife_0_clk |cam_cc_ife_0_csid_clk |cam_cc_cphy_rx_clk_src |gcc_camera_hf_axi_clk/ {print}' /sys/kernel/debug/clk/clk_summary 2>&1
echo '=== regulator states'
for r in pm8008i_l4 pm8008i_l6 pm8350c_l10; do for f in /sys/class/regulator/*/name; do if [ "$(cat $f)" = "$r" ]; then d=$(dirname $f); printf '%s: ' $r; cat $d/state 2>/dev/null; fi; done; done
wait $PID
echo "=== v4l log"; cat /tmp/v4l.log
ls -l /tmp/frame.raw
echo '=== dmesg tail'; dmesg | tail -10
