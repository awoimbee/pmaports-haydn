#!/bin/sh
echo "== kernel"; uname -a; cat /proc/uptime
echo "== partitions"
for p in boot_a vendor_boot_a boot_b vendor_boot_b; do
  printf '%s -> ' $p; readlink -f /dev/disk/by-partlabel/$p
done
echo "== free"; df -h / /tmp | tail -2
echo "== audio"; cat /proc/asound/cards; ls /sys/bus/aprbus/devices 2>/dev/null | head -3
echo "== failed units"; systemctl --failed --no-legend 2>/dev/null | head
