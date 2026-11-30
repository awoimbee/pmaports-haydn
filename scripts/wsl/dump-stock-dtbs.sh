#!/bin/bash
cd /home/arthur/stock-dtb/base || exit 1
for f in *.dtb; do
	b=${f%.dtb}
	dtc -I dtb -O dts "$f" -o "$b.dts" 2>/dev/null
	mid=$(grep -m1 'qcom,msm-id' "$b.dts" | tr -s ' ')
	bid=$(grep -m1 'qcom,board-id' "$b.dts" | tr -s ' ')
	model=$(grep -m1 'model = ' "$b.dts" | tr -s ' ')
	prot=$(grep -n 'protected-gpios\|reserved-gpios\|gpio-reserved-ranges' "$b.dts" | tr -s ' ')
	echo "=== $f | $model"
	echo "    $mid"
	echo "    $bid"
	[ -n "$prot" ] && echo "    PROPS: $prot"
done
