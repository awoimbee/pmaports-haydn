#!/bin/bash
cd /home/arthur/stock-dtb/ovl || exit 1
awk '/pinctrl@f100000/{f=1} f{print} f&&/^\t\t};/{exit}' 01.dts | head -60
echo "==== any gpio-related props in 01:"
grep -n -e 'gpio-reserved' -e 'protected-gpios' -e 'reserved-gpios' -e 'qcom,protected' 01.dts
echo "==== tlmm phandle users count:"
grep -c '&tlmm' 01.dts
