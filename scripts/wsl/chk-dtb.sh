#!/bin/bash
python3 - <<'EOF'
d=open('/mnt/c/Users/Arthur/haydn-vendor_boot-v3-nopinread.img','rb').read()
import struct
size=struct.unpack_from('<I',d,2100)[0]
open('/tmp/chk.dtb','wb').write(d[13856768:13856768+size])
print('dtb size', size)
EOF
dtc -I dtb -O dts /tmp/chk.dtb 2>/dev/null | grep -n 'gpio-reserved-ranges'
