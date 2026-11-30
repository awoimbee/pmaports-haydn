#!/usr/bin/env python3
"""Replace the DTB + cmdline in a v3 vendor_boot image."""
import struct, sys

src, dtb_path, dst, cmdline = sys.argv[1], sys.argv[2], sys.argv[3], sys.argv[4]
d = bytearray(open(src, 'rb').read())
assert d[:8] == b'VNDRBOOT', 'not vendor_boot'
hv, page = struct.unpack_from('<II', d, 8)
assert hv == 3
vsize = struct.unpack_from('<I', d, 24)[0]
hsize = struct.unpack_from('<I', d, 2096)[0]
print('header_size', hsize, 'vramdisk', vsize)

def align(x, a):
    return (x + a - 1) // a * a

dtb_off = align(page + vsize, page)
old_size = struct.unpack_from('<I', d, 2100)[0]
dtb = open(dtb_path, 'rb').read()
assert dtb[:4] == b'\xd0\x0d\xfe\xed'
print('dtb_off', dtb_off, 'old_size', old_size, 'new_size', len(dtb), 'total', len(d))

new = d[:dtb_off] + dtb
new += b'\0' * (len(d) - len(new))
struct.pack_into('<I', new, 2100, len(dtb))

cl = cmdline.encode()
assert len(cl) < 2048, 'cmdline too long'
new[28:28+2048] = cl.ljust(2048, b'\0')

open(dst, 'wb').write(new)
print('wrote', dst, len(new))
print('cmdline:', cmdline)
