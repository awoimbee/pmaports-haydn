#!/bin/sh
# Read-only hunt for the A/B slot metadata block.
echo '=== candidate partitions'
for p in misc devinfo metadata frp ssd persist; do
  l=/dev/disk/by-partlabel/$p
  [ -e "$l" ] && echo "  $p -> $(readlink -f $l) size=$(blockdev --getsize64 $l)"
done
echo
echo '=== misc: first 256 KiB, non-zero regions'
dd if=/dev/disk/by-partlabel/misc of=/tmp/misc.bin bs=4096 count=64 2>/dev/null
ls -l /tmp/misc.bin
python3 - <<'PY'
data = open('/tmp/misc.bin','rb').read()
nz = [i for i,b in enumerate(data) if b]
print('non-zero bytes:', len(nz), 'of', len(data))
if nz:
    print('first non-zero at', hex(nz[0]), 'last at', hex(nz[-1]))
    # print 16-byte rows around each non-zero run
    start = max(0, nz[0]-16)
    end = min(len(data), nz[-1]+17)
    for off in range(start, end, 16):
        row = data[off:off+16]
        if any(row):
            print('%#08x  %s  %s' % (off, row.hex(' '), ''.join(chr(c) if 32 <= c < 127 else '.' for c in row)))
for pat in (b'_a', b'a_', b'BLOC', b'COLC'):
    print(pat, [hex(i) for i in range(len(data)) if data.startswith(pat, i)][:6])
PY
echo
echo '=== same search in devinfo (if any)'
if [ -e /dev/disk/by-partlabel/devinfo ]; then
  dd if=/dev/disk/by-partlabel/devinfo of=/tmp/devinfo.bin bs=4096 count=8 2>/dev/null
  ls -l /tmp/devinfo.bin
  python3 - <<'PY'
data = open('/tmp/devinfo.bin','rb').read()
print('size', len(data), 'non-zero', sum(1 for b in data if b))
for off in range(0, len(data), 16):
    row = data[off:off+16]
    if any(row):
        print('%#08x  %s  %s' % (off, row.hex(' '), ''.join(chr(c) if 32 <= c < 127 else '.' for c in row)))
PY
fi
