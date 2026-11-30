#!/bin/sh
set -e
echo '== save current (working) vendor_boot_a'
dd if=/dev/sde23 of=/tmp/vendor_boot-lastgood.img bs=1048576 count=14
sha256sum /tmp/vendor_boot-lastgood.img
echo '== flash new DTB (safe cmdline, s11 = 952 mV)'
dd if=/tmp/vendor_boot-safe.img of=/dev/sde23 bs=1048576 conv=fsync
sync
echo -n 'readback: '; head -c "$(stat -c%s /tmp/vendor_boot-safe.img)" /dev/sde23 | sha256sum
echo -n 'expected: '; sha256sum /tmp/vendor_boot-safe.img
echo reboot
reboot
