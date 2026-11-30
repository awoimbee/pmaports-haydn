#!/bin/sh
set -e
echo '== kernel (boot_a)'
dd if=/tmp/boot-new.img of=/dev/sde12 bs=1048576 conv=fsync
sync
echo -n 'readback: '; head -c "$(stat -c%s /tmp/boot-new.img)" /dev/sde12 | sha256sum
echo -n 'expected: '; sha256sum /tmp/boot-new.img

echo '== vendor_boot (safe cmdline + DTB)'
dd if=/tmp/vendor_boot-safe.img of=/dev/sde23 bs=1048576 conv=fsync
sync
echo -n 'readback: '; head -c "$(stat -c%s /tmp/vendor_boot-safe.img)" /dev/sde23 | sha256sum
echo -n 'expected: '; sha256sum /tmp/vendor_boot-safe.img

echo '== modules'
rm -rf /lib/modules/7.2.0
mkdir -p /lib/modules/7.2.0
tar xzf /tmp/modules.tar.gz -C /lib/modules/7.2.0
depmod -a 7.2.0 2>/dev/null || true

echo '== reboot'
reboot
