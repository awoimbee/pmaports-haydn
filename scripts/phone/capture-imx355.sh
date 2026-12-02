#!/bin/sh
# Capture one raw frame from the Xiaomi Mi 11i ultra-wide (Sony IMX355).
# The frame is MIPI RAW10 packed, 3280x2464, stride 4112 bytes.
set -e
MEDIA=/dev/media0
VIDEO=/dev/video0

# locate the sensor subdev (index depends on probe order)
SENSOR=$(media-ctl -d "$MEDIA" -p 2>/dev/null | \
  awk '/entity [0-9]+: imx355/{f=1} f&&/device node name/{print $NF; exit}')
[ -n "$SENSOR" ] || { echo "imx355 subdev not found"; exit 1; }
echo "sensor: $SENSOR"

# CSIPHY1 -> CSID0 -> VFE0 RDI0
media-ctl -d "$MEDIA" -l '"msm_csiphy1":1->"msm_csid0":0[1],"msm_csid0":1->"msm_vfe0_rdi0":0[1]'

# full resolution, 4-lane 10-bit Bayer (SRGGB10 -> V4L2 pRAA)
media-ctl -d "$MEDIA" -V '"imx355 6-001a":0[fmt:SRGGB10_1X10/3280x2464],"msm_csiphy1":0[fmt:SRGGB10_1X10/3280x2464],"msm_csiphy1":1[fmt:SRGGB10_1X10/3280x2464],"msm_csid0":0[fmt:SRGGB10_1X10/3280x2464],"msm_csid0":1[fmt:SRGGB10_1X10/3280x2464],"msm_vfe0_rdi0":0[fmt:SRGGB10_1X10/3280x2464]'

# long exposure + max gain; there is no 3A on the raw path
v4l2-ctl -d "$SENSOR" --set-ctrl=exposure=1296,analogue_gain=960,digital_gain=1024

OUT=${1:-/tmp/frame.raw}
rm -f "$OUT"
v4l2-ctl -d "$VIDEO" \
  --set-fmt-video=width=3280,height=2464,pixelformat=pRAA \
  --stream-mmap --stream-count=1 --stream-to="$OUT"
ls -l "$OUT"
echo "unpack with: raw10_2png2.py $OUT frame.png 3280 2464 4112 RGGB"
