#!/bin/sh
for n in 3 4 5 6; do
  echo "--- i2c-$n"
  i2cdetect -y $n 2>&1 | tail -9
done
echo '=== dmesg around deferred probe'
dmesg | grep -B4 -A2 'deferred_probe_work_func' | head -20
