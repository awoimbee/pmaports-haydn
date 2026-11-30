#!/bin/sh
echo '=== misc partition'
ls -l /dev/disk/by-partlabel/ 2>/dev/null | grep -i misc
M=$(ls /dev/disk/by-partlabel/misc 2>/dev/null || echo /dev/sda1)
echo "using $M"
echo
echo '=== bootloader_control (offset 2048, 64 bytes)'
dd if="$M" bs=1 skip=2048 count=64 2>/dev/null | od -An -tx1 -v
echo
echo '=== parsed'
dd if="$M" bs=1 skip=2048 count=64 2>/dev/null | python3 -c "
import sys
b = sys.stdin.buffer.read()
print('raw:', b.hex())
magic = int.from_bytes(b[4:8], 'little')
print('magic: %#x %s' % (magic, 'BLOC' if magic == 0x424c4f43 else '???'))
ver = b[8]; nb = b[9]; rsv = b[10]; sfx = b[11]
print('version %d, nb_slot %d, slot_suffix %d (%r)' % (ver, nb, sfx, b[:4]))
for i in range(4):
    o = 12 + i*4
    pri, tries, succ, boot = b[o], b[o+1], b[o+2], b[o+3]
    print('slot %d: priority=%d tries_remaining=%d successful=%d bootable=%d' % (i, pri, tries, succ, boot))
"
