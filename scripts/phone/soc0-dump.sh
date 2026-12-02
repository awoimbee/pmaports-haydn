#!/bin/sh
for f in family machine revision soc_id; do
  printf '%s=' "$f"
  cat /sys/devices/soc0/$f
done
