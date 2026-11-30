#!/bin/bash
set -e
X=/tmp/ird/x
cd "$X"

# neutral VID/PID so Windows does not match the Android ADB INF; it will then
# use usbccgp for the composite device and class-match ACM (usbser) + NCM.
grep -q deviceinfo_usb_idVendor usr/share/deviceinfo/deviceinfo || {
	cat >> usr/share/deviceinfo/deviceinfo <<'EOF'

# USB gadget identity (test image): avoid Android ADB INF so Windows uses
# the composite + class drivers (CDC ACM -> COM port, NCM -> network).
deviceinfo_usb_idVendor="0x1209"
deviceinfo_usb_idProduct="0x0001"
EOF
}
tail -6 usr/share/deviceinfo/deviceinfo

rm -f /tmp/initramfs-new
find . -xdev -print0 | cpio --null -o --format=newc --owner=0:0 --quiet 2>/dev/null | zstd -19 -T0 -q -o /tmp/initramfs-new
ls -l /tmp/initramfs-new
echo "=== verify ==="
zstd -dcf /tmp/initramfs-new | cpio -it --quiet 2>/dev/null | wc -l
