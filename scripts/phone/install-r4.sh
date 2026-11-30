#!/bin/sh
set -e
echo '== kernel (boot_a)'
dd if=/tmp/boot-new.img of=/dev/sde12 bs=1048576 conv=fsync
sync
echo -n 'boot readback: '; head -c "$(stat -c%s /tmp/boot-new.img)" /dev/sde12 | sha256sum
echo -n 'boot expected: '; sha256sum /tmp/boot-new.img

echo '== vendor_boot (safe cmdline)'
dd if=/tmp/vendor_boot-safe.img of=/dev/sde23 bs=1048576 conv=fsync
sync
echo -n 'vb readback: '; head -c "$(stat -c%s /tmp/vendor_boot-safe.img)" /dev/sde23 | sha256sum
echo -n 'vb expected: '; sha256sum /tmp/vendor_boot-safe.img

echo '== modules'
rm -rf /lib/modules/7.2.0
mkdir -p /lib/modules/7.2.0
tar xzf /tmp/modules.tar.gz -C /lib/modules/7.2.0
depmod -a 7.2.0 2>&1 | head -3 || true
ls /lib/modules/7.2.0 | head -4

echo '== firmware'
tar xzf /tmp/fw.tar.gz -C /lib/firmware/
chmod -R a+rX /lib/firmware/qcom /lib/firmware/qca /lib/firmware/ath11k 2>/dev/null || true
ls -l /lib/firmware/ath11k/WCN6855/hw2.0/
echo '== done (not rebooting)'
