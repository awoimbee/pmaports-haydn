#!/bin/sh
set -e
dd if=/tmp/vendor_boot-new.img of=/dev/sde23 bs=1048576 conv=fsync
sync
echo -n 'readback: '; head -c "$(stat -c%s /tmp/vendor_boot-new.img)" /dev/sde23 | sha256sum
echo -n 'expected: '; sha256sum /tmp/vendor_boot-new.img
echo reboot
reboot
