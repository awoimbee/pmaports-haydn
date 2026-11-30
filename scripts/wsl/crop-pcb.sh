#!/bin/bash
set -e
cd '/mnt/c/Users/Arthur/Downloads/Xiaomi_Redmi_K40_Pro_Schematic_Diagram' || exit 1
PDF='Redmi K40 Pro (haydn) PCB Layout.pdf'
mkdir -p /tmp/pcb-crops
# page 1 around TP7307
pdftoppm -f 1 -l 1 -r 400 -x 1200 -y 2450 -W 1300 -H 1100 -png "$PDF" /tmp/pcb-crops/tp7307
# page 2 around TP7308
pdftoppm -f 2 -l 2 -r 400 -x 1050 -y 2500 -W 1300 -H 1100 -png "$PDF" /tmp/pcb-crops/tp7308
ls -lh /tmp/pcb-crops
cp /tmp/pcb-crops/*.png /mnt/c/Users/Arthur/AppData/Local/Temp/opencode/
