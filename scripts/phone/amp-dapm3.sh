#!/bin/sh
D="/sys/kernel/debug/asoc/Xiaomi Mi 11i"
echo '=== 0040 dapm head'
head -40 "$D/cs35l41.1-0040/dapm" 2>&1
echo '=== grep Amp/AMP'
grep -n -i 'amp' "$D/cs35l41.1-0040/dapm" 2>&1 | head -10
grep -n -i 'amp' "$D/cs35l41.1-0041/dapm" 2>&1 | head -10
