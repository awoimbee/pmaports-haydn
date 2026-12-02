#!/bin/sh
for b in 0 -1 -2 -3; do
	printf 'boot %s: ' $b
	journalctl -k -b $b --no-pager -o cat 2>/dev/null | grep -E 'Linux version|SCP_INTMASK1|initialization failed|Impedance' | sed 's/(.*//' | tr '\n' '|' | cut -c1-220; echo
done
echo "== sdw slaves"
for d in /sys/bus/soundwire/devices/sdw:*; do
	[ -e "$d/status" ] && echo "$(basename $d) status=$(cat $d/status 2>/dev/null) driver=$(basename $(readlink -f $d/driver 2>/dev/null) 2>/dev/null)"
done
ls /sys/bus/soundwire/devices/
