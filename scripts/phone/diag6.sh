#!/bin/sh
for p in boot_a vendor_boot_a; do
	d=$(readlink -f /dev/disk/by-partlabel/$p)
	case $p in boot_a) n=17805312;; vendor_boot_a) n=14221312;; esac
	echo "$p $(head -c $n $d | sha256sum | cut -d' ' -f1)"
done
echo "== /boot"; ls -l --time-style=+%H:%M /boot | head
grep -nE 'flash|partition|boot-deploy' /var/log/apk.log | grep -iE 'flash|dd |writ' | tail -5
echo "== deviceinfo flash vars"; grep -E 'flash_method|kernel_partition|bootimg' /usr/share/deviceinfo/xiaomi-haydn 2>/dev/null | head
