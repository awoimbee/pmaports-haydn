#!/bin/bash
set -e
D=/home/arthur/code/linux-sm8250-7.2.0/arch/arm64/boot/dts/qcom/sm8350-xiaomi-haydn-full.dts
sed -i 's/gpio-reserved-ranges = <0 204>;/gpio-reserved-ranges = <52 8>;/' "$D"

python3 - "$D" <<'PYEOF'
import sys
p = sys.argv[1]
s = open(p).read()
s = s.replace('&ufs_mem_hc {\n\tstatus = "disabled";', '&ufs_mem_hc {\n\tstatus = "okay";')
s = s.replace('&ufs_mem_phy {\n\tstatus = "disabled";', '&ufs_mem_phy {\n\tstatus = "okay";')
open(p, 'w').write(s)
PYEOF

grep -n 'gpio-reserved-ranges' "$D"
grep -n -A3 '&ufs_mem_hc {' "$D"
grep -n -A3 '&ufs_mem_phy {' "$D"
