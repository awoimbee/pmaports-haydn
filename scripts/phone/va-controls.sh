#!/bin/sh
amixer -c 0 controls | grep -iE "'VA|DMIC|DEC0" | while IFS= read -r l; do
	n=$(echo "$l" | sed -n "s/.*name='\(.*\)'/\1/p")
	v=$(amixer -c 0 cget "name='$n'" | sed -n 's/.*: values=//p')
	r=$(amixer -c 0 cget "name='$n'" | grep -oE 'min=[0-9-]+,max=[0-9]+|items=[0-9]+' | head -1)
	printf '%-36s %-10s %s\n' "$n" "$v" "$r"
done
