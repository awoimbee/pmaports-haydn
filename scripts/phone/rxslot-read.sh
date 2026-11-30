#!/bin/sh
for d in 1-0040 1-0041; do
  echo "=== $d"
  for r in 0004820 0004800 0002014; do
    v=$(awk -F': ' -v pat="^$r:" '$0 ~ pat {print $2}' /sys/kernel/debug/regmap/$d/registers)
    echo "$r = $v"
  done
done
