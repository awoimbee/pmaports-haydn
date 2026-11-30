#!/bin/sh
echo '=== slot info before'
qbootctl 2>&1
echo
echo "slot a successful before: $(qbootctl -n _a 2>&1)"
echo
echo '=== GPT attributes before (whole disk /dev/sde)'
python3 - <<'PY'
import struct
def dump(dev):
    f = open(dev, 'rb')
    f.seek(512)
    hdr = f.read(92)
    sig = hdr[:8]
    if sig != b'EFI PART':
        print('  no GPT at LBA1 of', dev, sig)
        return
    entlba, nent, entsz = struct.unpack_from('<QIII', hdr, 72)[0], struct.unpack_from('<I', hdr, 80)[0], struct.unpack_from('<I', hdr, 84)[0]
    f.seek(entlba * 512)
    table = f.read(nent * entsz)
    for i in range(nent):
        e = table[i*entsz:(i+1)*entsz]
        n = e[56:56+72].decode('utf-16-le').rstrip('\0')
        if n.startswith('boot') or n.startswith('vendor_boot'):
            attr = struct.unpack_from('<Q', e, 48)[0]
            print(f'  {n:16s} attrs={attr:#018x}  active={"Y" if attr & (1<<2) else "n"}'
                  f' successful={"Y" if attr & (1<<6) else "n"} unbootable={"Y" if attr & (1<<7) else "n"}')
dump('/dev/sde')
PY
echo
echo '=== mark current boot successful'
qbootctl -m 2>&1
echo "exit=$?"
echo
echo '=== slot info after'
qbootctl 2>&1
echo "slot a successful after: $(qbootctl -n _a 2>&1)"
echo
echo '=== GPT attributes after'
python3 - <<'PY'
import struct
f = open('/dev/sde', 'rb')
f.seek(512)
hdr = f.read(92)
entlba, nent, entsz = struct.unpack_from('<QIII', hdr, 72)[0], struct.unpack_from('<I', hdr, 80)[0], struct.unpack_from('<I', hdr, 84)[0]
f.seek(entlba * 512)
table = f.read(nent * entsz)
for i in range(nent):
    e = table[i*entsz:(i+1)*entsz]
    n = e[56:56+72].decode('utf-16-le').rstrip('\0')
    if n.startswith('boot') or n.startswith('vendor_boot'):
        attr = struct.unpack_from('<Q', e, 48)[0]
        print(f'  {n:16s} attrs={attr:#018x}  active={"Y" if attr & (1<<2) else "n"}'
              f' successful={"Y" if attr & (1<<6) else "n"} unbootable={"Y" if attr & (1<<7) else "n"}')
PY
