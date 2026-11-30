#!/usr/bin/env python3
"""Rebuild a v3 vendor_boot: header + vendor_ramdisk + dtb."""
import struct, sys

base, ramdisk_path, dtb_path, dst, cmdline = sys.argv[1:6]

b = open(base, 'rb').read(4096)
assert b[:8] == b'VNDRBOOT'
ramdisk = open(ramdisk_path, 'rb').read()
dtb = open(dtb_path, 'rb').read()
assert dtb[:4] == b'\xd0\x0d\xfe\xed', 'not a dtb'

head = bytearray(b)
hv, page = struct.unpack_from('<II', head, 8)
assert hv == 3 and page == 4096
hsize = struct.unpack_from('<I', head, 2096)[0]

cl = cmdline.encode()
assert len(cl) < 2048
head[28:28+2048] = cl.ljust(2048, b'\0')
struct.pack_into('<I', head, 24, len(ramdisk))       # vendor_ramdisk_size
struct.pack_into('<I', head, 2100, len(dtb))         # dtb_size


def align(x, a):
    return (x + a - 1) // a * a

out = bytearray(head)
out += b'\0' * (page - len(out))
assert len(out) == page
out += ramdisk
out += b'\0' * (align(len(out), page) - len(out))
dtb_off = len(out)
out += dtb
out += b'\0' * (align(len(out), page) - len(out))
open(dst, 'wb').write(out)
print(f'header_size={hsize} ramdisk={len(ramdisk)} dtb_off={dtb_off} dtb={len(dtb)} total={len(out)}')
print('cmdline:', cmdline)
