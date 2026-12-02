#!/bin/sh
set -e
echo '== vendor_boot only'
dd if=/tmp/vendor_boot-safe.img of=/dev/sde23 bs=1048576 conv=fsync
sync
echo -n 'readback: '; head -c "$(stat -c%s /tmp/vendor_boot-safe.img)" /dev/sde23 | sha256sum
echo -n 'expected: '; sha256sum /tmp/vendor_boot-safe.img
echo reboot
reboot
