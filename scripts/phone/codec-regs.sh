#!/bin/sh
D=/sys/kernel/debug/regmap/sdw:3:0:0217:010d:00:3-wcd938x_csr
echo '=== range'
cat $D/range 2>&1
echo '=== analog micbias regs'
grep -E '0302[0-9]:|030(1|2|3)[0-9a-f]:' $D/registers 2>/dev/null | head -20
echo '=== total registers'
wc -l < $D/registers 2>/dev/null
echo '=== last lines'
tail -5 $D/registers 2>/dev/null
