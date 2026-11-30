#!/usr/bin/env python3
"""Build an Android boot.img v3 with a gzip kernel and no ramdisk.

boot_img_hdr_v3:
  0  magic[8]
  8  kernel_size
 12  ramdisk_size
 16  os_version
 20  header_size
 24  reserved[4]
 40  header_version
 44  cmdline[1536]
Page size is fixed at 4096 for v3.
"""
import struct, sys

template, kernel, dst = sys.argv[1:4]
PAGE = 4096

hdr = bytearray(open(template, 'rb').read(PAGE))
assert hdr[:8] == b'ANDROID!'
ver = struct.unpack_from('<I', hdr, 40)[0]
assert ver == 3, f'expected header v3, got {ver}'
print('header_size', struct.unpack_from('<I', hdr, 20)[0])

kern = open(kernel, 'rb').read()
assert kern[:2] == b'\x1f\x8b', 'kernel is not gzip'

struct.pack_into('<I', hdr, 8, len(kern))   # kernel_size
struct.pack_into('<I', hdr, 12, 0)          # ramdisk_size

out = bytearray(hdr)
assert len(out) == PAGE
out += kern
if len(out) % PAGE:
    out += b'\0' * (PAGE - len(out) % PAGE)

open(dst, 'wb').write(out)
print(f'kernel={len(kern)} total={len(out)} -> {dst}')
