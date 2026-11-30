#!/bin/bash
cd /home/arthur/stock-dtb/ovl || exit 1
echo "== files mentioning xiaomi/haydn:"
grep -l -e xiaomi -e haydn *.dts

echo "== board-id 0x10008 overlays:"
for f in 00 01 18 29 32 34 44 46 47; do
	echo "--- $f"
	grep -m3 -E 'model = ' "$f.dts"
	grep -m1 -n 'pinctrl@f100000' "$f.dts"
done
