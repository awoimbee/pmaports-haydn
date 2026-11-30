#!/bin/bash
cd /tmp || exit 1
pdfinfo "MI 11i/Mi 11i schematic+pcb.pdf" | grep Pages
n=$(pdfinfo "MI 11i/Mi 11i schematic+pcb.pdf" | awk '/^Pages:/ {print $2}')
for p in $(seq 1 "$n"); do
  if pdftotext -f "$p" -l "$p" "MI 11i/Mi 11i schematic+pcb.pdf" - 2>/dev/null | grep -q 'DEBUG_UART'; then
    echo "PAGE $p"
  fi
done
