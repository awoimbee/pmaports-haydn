#!/bin/sh
echo '=== qbootctl on the phone'
command -v qbootctl || echo 'qbootctl: not installed'
echo
echo '=== any unit or init script'
for f in /usr/lib/systemd/system/qbootctl.service /etc/init.d/qbootctl /etc/systemd/system/*/qbootctl.service; do
  [ -e "$f" ] && echo "  $f"
done
ls /usr/lib/systemd/system/ | grep -i qbootctl || echo '  no qbootctl unit in /usr/lib/systemd/system'
echo
echo '=== soc-qcom subpackages installed'
apk info 2>/dev/null | grep -i 'qbootctl\|soc-qcom' || echo '  none'
echo
echo '=== GPT attributes of boot_a (primary GPT entry)'
python3 - <<'PY'
import struct, subprocess
dev = '/dev/disk/by-partlabel/boot_a'
# read the GPT header (LBA 1) to find the entry array
f = open(dev, 'rb')
f.seek(512)
hdr = f.read(512)
sig, rev, hsize, crc, rsv, mylba, altlba, first, last, guid, entlba, nent, entsz, entcrc = \
    struct.unpack('<8sIIIIQQQQ16sQIII', hdr[:92])
print('GPT sig', sig, 'entries LBA', entlba, 'count', nent, 'size', entsz)
f.seek(entlba * 512)
table = f.read(nent * entsz)
def u16(b, o): return struct.unpack_from('<H', b, o)[0]
def name(b, o): return b[o:o+72].decode('utf-16-le').rstrip('\0')
found = {}
for i in range(nent):
    e = table[i*entsz:(i+1)*entsz]
    n = name(e, 56)
    attr = struct.unpack_from('<Q', e, 48)[0]
    if n.startswith('boot') or n in ('vendor_boot_a','vendor_boot_b'):
        print(f'  {n:16s} attrs={attr:#018x}')
PY
