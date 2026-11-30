#!/bin/bash
cd /home/arthur/stock-dtb || exit 1
python3 - <<'EOF'
import struct, os
d=open('dtbo_a.img','rb').read()
magic,tsize,hsize,esize,ecount,eoff,page,ver=struct.unpack_from('>IIIIIIII',d,0)
os.makedirs('ovl', exist_ok=True)
for k in range(ecount):
    base=eoff+k*esize
    sz,off,pid,rev=struct.unpack_from('>IIII',d,base)
    open(f'ovl/{k:02d}.dtb','wb').write(d[off:off+sz])
print('extracted', ecount)
EOF
for f in ovl/*.dtb; do
	b=${f%.dtb}
	dtc -I dtb -O dts "$f" -o "$b.dts" 2>/dev/null
	bid=$(grep -m1 'qcom,board-id' "$b.dts" | tr -s ' \t' ' ')
	mid=$(grep -m1 'qcom,msm-id' "$b.dts" | tr -s ' \t' ' ')
	echo "$b | $bid | $mid"
done
