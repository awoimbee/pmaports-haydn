#!/bin/sh
set -e
echo '== vendor_boot'
dd if=/tmp/vendor_boot-safe.img of=/dev/sde23 bs=1048576 conv=fsync
sync
echo -n 'readback: '; head -c "$(stat -c%s /tmp/vendor_boot-safe.img)" /dev/sde23 | sha256sum
echo -n 'expected: '; sha256sum /tmp/vendor_boot-safe.img
echo '== modem.mbn'
tar xzf /tmp/modem.tar.gz -C /lib/firmware/qcom/sm8350/xiaomi/haydn/
chmod a+r /lib/firmware/qcom/sm8350/xiaomi/haydn/modem.mbn
ls -l /lib/firmware/qcom/sm8350/xiaomi/haydn/modem.mbn
echo reboot
reboot
