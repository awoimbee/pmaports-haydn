#!/bin/sh
# The vendor sensor registry/JSON ships an all-zero accelerometer mount
# matrix, so libssc falls back to identity.  On the Mi 11i the DSP's
# accelerometer/gyro axes are the negative of what iio-sensor-proxy expects
# (gravity-down), which makes the screen rotation and the gyro "up" inverted.
# Set the placement matrix to -identity (all three axes negated).
B=/usr/share/qcom/sm8350/xiaomi/haydn

# 1. pretty-printed sensor config (the DSP reads this at startup)
CFG=$B/sensors/config/sm8350_lsm6dso_0.json
if [ -f "$CFG" ]; then
  awk '
  /^[[:space:]]*"\.placement"[[:space:]]*:/ { inpl=1; idx=-1; print; next }
  inpl && /^[[:space:]]*"[0-9]+"[[:space:]]*:/ {
    if (match($0, /"[0-9]+"/))
      idx = substr($0, RSTART+1, RLENGTH-2) + 0
  }
  inpl && /"data"/ {
    if (idx==0 || idx==4 || idx==8)
      sub(/"data"[[:space:]]*:[[:space:]]*"[^"]*"/, "\"data\": \"-1.0\"")
    else
      sub(/"data"[[:space:]]*:[[:space:]]*"[^"]*"/, "\"data\": \"0.0\"")
    if (idx==11) inpl=0
  }
  { print }
  ' "$CFG" > /tmp/lsm6dso_0.json.new && mv /tmp/lsm6dso_0.json.new "$CFG"
  chown root:fastrpc "$CFG"; chmod 644 "$CFG"
  echo "patched $CFG"
fi

# 2. compact registry copy
REG=$B/sensors/registry/registry/lsm6dso_0_platform.placement
if [ -f "$REG" ]; then
  sed -i 's/"0":{"type":"flt","ver":"0","data":"[^"]*"}/"0":{"type":"flt","ver":"0","data":"-1.00000000"}/' "$REG"
  sed -i 's/"4":{"type":"flt","ver":"0","data":"[^"]*"}/"4":{"type":"flt","ver":"0","data":"-1.00000000"}/' "$REG"
  sed -i 's/"8":{"type":"flt","ver":"0","data":"[^"]*"}/"8":{"type":"flt","ver":"0","data":"-1.00000000"}/' "$REG"
  chown root:fastrpc "$REG"; chmod 644 "$REG"
  echo "patched $REG"
fi

echo "done - restart hexagonrpcd-sdsp or reboot"
