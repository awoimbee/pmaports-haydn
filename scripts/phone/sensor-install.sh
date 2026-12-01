#!/bin/sh
# Install the proprietary sensor files into the hexagonrpcd HexagonFS root.
# Usage: sensor-install.sh <haydn-hexagonfs.tar.gz>
# The tarball must contain sensors/sns_reg.conf, sensors/config/ and
# sensors/registry/ (contents of persist/sensors/registry/registry).
set -e
BASE=/usr/share/qcom/sm8350/xiaomi/haydn
TAR=${1:?usage: $0 <tarball>}

tar xzf "$TAR" -C "$BASE"
chown -R root:fastrpc "$BASE"/sensors "$BASE"/socinfo 2>/dev/null || true
chmod -R a+rX        "$BASE"/sensors "$BASE"/socinfo 2>/dev/null || true
systemctl restart hexagonrpcd-sdsp
sleep 3
ssccli --sensor accelerometer --timeout 5
