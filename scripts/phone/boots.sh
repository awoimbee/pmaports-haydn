#!/bin/sh
journalctl --list-boots --no-pager 2>/dev/null | tail -14 | while read idx id rest; do
	k=$(journalctl -k -b $idx --no-pager -o cat 2>/dev/null)
	v=$(echo "$k" | grep -m1 -o 'SMP PREEMPT .* UTC' | cut -c13-40)
	s=$(echo "$k" | grep -c 'SCP_INTMASK1')
	z=$(echo "$k" | grep -c 'Impedance detect')
	printf '%4s %-32s build=%-28s sdw_fail=%s zdet=%s\n' "$idx" "$(echo $rest | cut -c1-30)" "$v" "$s" "$z"
done
