#!/bin/sh
# Install the xiaomi-haydn-cleanup kernel: vendor_boot_a (DTB), boot_a and the
# 7.3.0 modules, then reboot.  Aborts before rebooting if a readback differs.
set -e
REL=$(cat /tmp/kernel.release)

write() {
	img=$1; part=$(readlink -f /dev/disk/by-partlabel/$2)
	echo "== $2 ($part)"
	dd if="$img" of="$part" bs=1048576 conv=fsync 2>/dev/null
	sync
	got=$(head -c "$(stat -c%s "$img")" "$part" | sha256sum | cut -d' ' -f1)
	want=$(sha256sum "$img" | cut -d' ' -f1)
	echo "   $got"
	[ "$got" = "$want" ] || { echo "   READBACK MISMATCH, not rebooting"; exit 1; }
}

write /tmp/vendor_boot.img vendor_boot_a
write /tmp/boot.img boot_a

echo "== modules ($REL)"
rm -rf "/lib/modules/$REL"
mkdir -p "/lib/modules/$REL"
tar xzf /tmp/modules.tar.gz -C "/lib/modules/$REL"
depmod -a "$REL" 2>/dev/null || true
ls "/lib/modules/$REL" | head -3
sync
echo reboot
systemctl reboot
