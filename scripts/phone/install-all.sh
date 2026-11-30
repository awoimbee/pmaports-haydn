#!/bin/sh
# Runs on the phone (as root) after the files were scp'd to /tmp.
set -e
echo '== kernel (boot_a = sde12)'
if [ -f /tmp/boot-new.img ]; then
  dd if=/tmp/boot-new.img of=/dev/sde12 bs=1048576 conv=fsync
  sync
  echo -n 'readback: '; head -c "$(stat -c%s /tmp/boot-new.img)" /dev/sde12 | sha256sum
  echo -n 'expected: '; sha256sum /tmp/boot-new.img
fi

echo '== vendor_boot (vendor_boot_a = sde23)'
if [ -f /tmp/vendor_boot-new.img ]; then
  dd if=/tmp/vendor_boot-new.img of=/dev/sde23 bs=1048576 conv=fsync
  sync
  echo -n 'readback: '; head -c "$(stat -c%s /tmp/vendor_boot-new.img)" /dev/sde23 | sha256sum
  echo -n 'expected: '; sha256sum /tmp/vendor_boot-new.img
fi

echo '== modules'
if [ -f /tmp/modules.tar.gz ]; then
  ver=$(cat /tmp/kernel-release 2>/dev/null || echo 7.2.0)
  rm -rf "/lib/modules/$ver"
  mkdir -p "/lib/modules/$ver"
  tar xzf /tmp/modules.tar.gz -C "/lib/modules/$ver"
  depmod -a "$ver" || true
  echo "modules installed: $(ls /lib/modules/$ver | head -3)"
fi

echo '== firmware'
if [ -f /tmp/fw.tar.gz ]; then
  tar xzf /tmp/fw.tar.gz -C /lib/firmware/
  chmod -R a+rX /lib/firmware/qcom /lib/firmware/qca /lib/firmware/ath11k 2>/dev/null || true
  echo "firmware: $(ls /lib/firmware/qcom/sm8350/xiaomi/haydn | wc -l) haydn files"
fi

echo '== done'
