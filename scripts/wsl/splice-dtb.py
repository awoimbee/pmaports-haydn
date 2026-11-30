import struct, sys

base, new_dtb_path, out = sys.argv[1:4]
page = 4096
b = open(base, 'rb').read()
assert b[:8] == b'VNDRBOOT', b[:8]
hv, pg = struct.unpack_from('<II', b, 8)
assert hv == 3 and pg == page, (hv, pg)
ramdisk_size = struct.unpack_from('<I', b, 24)[0]
old_dtb_size = struct.unpack_from('<I', b, 2100)[0]
cmdline = b[28:28+2048].split(b'\0')[0]
dtb_addr = struct.unpack_from('<Q', b, 2104)[0]

head = bytearray(b[:page])
ramdisk = b[page:page+ramdisk_size]
assert len(ramdisk) == ramdisk_size
new_dtb = open(new_dtb_path, 'rb').read()
assert new_dtb[:4] == b'\xd0\x0d\xfe\xed', 'not a dtb'

struct.pack_into('<I', head, 2100, len(new_dtb))

def align(x, a): return (x + a - 1) // a * a

o = bytearray(head)
o += b'\0' * (page - len(o))
o += ramdisk
o += b'\0' * (align(len(o), page) - len(o))
o += new_dtb
o += b'\0' * (align(len(o), page) - len(o))
open(out, 'wb').write(o)

print(f'ramdisk={ramdisk_size} old_dtb={old_dtb_size} new_dtb={len(new_dtb)} dtb_addr={dtb_addr:#x}')
print(f'cmdline={cmdline.decode()}')
print(f'total={len(o)}')
