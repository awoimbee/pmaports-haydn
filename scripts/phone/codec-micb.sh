#!/bin/sh
D=/sys/kernel/debug/regmap/sdw:3:0:0217:010d:00:3-wcd938x_csr
grep -E '^302[0-9a-f]:' $D/registers 2>/dev/null
echo '=== digital clk ctl'
grep -E '^301[0-9a-f]:|^300[0-9a-f]:' $D/registers 2>/dev/null | head -20
