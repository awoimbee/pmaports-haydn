#!/usr/bin/env python3
# Patch the cmdline of a v3 vendor_boot image in place (same header layout).
import sys, struct

src, dst = sys.argv[1], sys.argv[2]
new = sys.argv[3].encode()

d = bytearray(open(src, 'rb').read())
assert d[:8] == b'VNDRBOOT', 'not a vendor_boot image'
hv, ps = struct.unpack_from('<II', d, 8)
assert hv == 3, f'header version {hv}'
old = bytes(d[28:28+2048]).split(b'\0')[0]
print('old:', old.decode())
if len(new) > 2047:
    raise SystemExit('cmdline too long')
d[28:28+2048] = new.ljust(2048, b'\0')
open(dst, 'wb').write(d)
print('new:', new.decode())
print('wrote', dst, len(d), 'bytes')
