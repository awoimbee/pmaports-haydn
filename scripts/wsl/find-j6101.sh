#!/bin/bash
cd /tmp || exit 1
PDF='MI 11i/Mi 11i schematic+pcb.pdf'
for p in $(seq 1 69); do
  if pdftotext -f "$p" -l "$p" "$PDF" - 2>/dev/null | grep -q 'J6101'; then
    echo "PAGE $p"
  fi
done
