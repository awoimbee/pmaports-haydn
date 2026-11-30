#!/bin/bash
set -e
cd '/mnt/c/Users/Arthur/Downloads/Xiaomi_Redmi_K40_Pro_Schematic_Diagram' || exit 1
PDF='Redmi K40 Pro (haydn) PCB Layout.pdf'
pdftoppm -f 1 -l 1 -r 600 -x 1950 -y 3850 -W 1400 -H 1400 -png "$PDF" /tmp/pcb-crops/tp7307b
ffmpeg -hide_banner -loglevel error -i /tmp/pcb-crops/tp7307b-1.png \
  -vf "drawbox=x=640:y=640:w=12:h=12:color=red@0.9:t=3,drawbox=x=620:y=646:w=52:h=2:color=red@0.9:t=fill,drawbox=x=646:y=620:w=2:h=52:color=red@0.9:t=fill" \
  -frames:v 1 /tmp/pcb-crops/tp7307-marked.png -y
ls -lh /tmp/pcb-crops/tp7307b-1.png /tmp/pcb-crops/tp7307-marked.png
cp /tmp/pcb-crops/tp7307-marked.png /mnt/c/Users/Arthur/AppData/Local/Temp/opencode/
