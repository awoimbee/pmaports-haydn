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

# The vendor files carry an all-zero accelerometer mount matrix; apply the
# Mi 11i correction before starting the DSP.
sh "$(dirname "$0")"/accel-mount-fix.sh || true

systemctl restart hexagonrpcd-sdsp
sleep 3
ssccli --sensor accelerometer --timeout 5
