#!/bin/sh
ls -l /sys/kernel/debug/regmap/1-0040/
echo '=== access help'
cat /sys/kernel/debug/regmap/1-0040/access 2>&1 | head -5
echo '=== try read 0x2c04 via access'
echo 'r 0x2c04' > /sys/kernel/debug/regmap/1-0040/access 2>&1 && cat /sys/kernel/debug/regmap/1-0040/access 2>&1 | head -3
