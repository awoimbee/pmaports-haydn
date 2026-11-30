#!/bin/sh
# Install the 7.3.0 kernel: boot_a, the matching DTB vendor_boot, and modules.
set -e
REL=7.3.0

echo '== vendor_boot (DTB, panic= removed)'
dd if=/tmp/vendor_boot-safe.img of=/dev/sde23 bs=1048576 conv=fsync
sync
echo -n 'readback: '; head -c "$(stat -c%s /tmp/vendor_boot-safe.img)" /dev/sde23 | sha256sum
echo -n 'expected: '; sha256sum /tmp/vendor_boot-safe.img

echo '== kernel (boot_a)'
dd if=/tmp/boot-new.img of=/dev/sde12 bs=1048576 conv=fsync
sync
echo -n 'readback: '; head -c "$(stat -c%s /tmp/boot-new.img)" /dev/sde12 | sha256sum
echo -n 'expected: '; sha256sum /tmp/boot-new.img

echo '== modules'
rm -rf "/lib/modules/$REL"
mkdir -p "/lib/modules/$REL"
tar xzf /tmp/modules.tar.gz -C "/lib/modules/$REL"
depmod -a "$REL" 2>/dev/null || true
ls "/lib/modules/$REL" | head

echo reboot
reboot
