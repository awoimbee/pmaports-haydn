#!/bin/bash
cd /tmp || exit 1
PDF="MI 11i/Mi 11i schematic+pcb.pdf"
n=$(pdfinfo "$PDF" | awk '/^Pages:/ {print $2}')
for p in $(seq 1 "$n"); do
  echo "===== PAGE $p ====="
  pdftotext -f "$p" -l "$p" "$PDF" - 2>/dev/null | awk 'NF {print; c++} c>=4 {exit}'
done
