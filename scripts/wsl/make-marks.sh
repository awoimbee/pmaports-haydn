#!/bin/bash
set -e
cd '/mnt/c/Users/Arthur/Downloads/Xiaomi_Redmi_K40_Pro_Schematic_Diagram' || exit 1
PDF='Redmi K40 Pro (haydn) PCB Layout.pdf'
OUT=/mnt/c/Users/Arthur/Documents
FONT=/usr/share/fonts/truetype/DejaVuSans-Bold.ttf

# Close-up around TP7307 (top side)
ffmpeg -hide_banner -loglevel error -i /tmp/pcb-crops/area7307-1.png \
  -vf "drawbox=x=735:y=400:w=45:h=45:color=red@1:t=4,drawtext=fontfile=$FONT:text='TP7307 TX':x=790:y=385:fontsize=42:fontcolor=red" \
  -frames:v 1 "$OUT/haydn-TP7307-closeup.png" -y

# Close-up around TP7308 (bottom side)
pdftoppm -f 2 -l 2 -r 1200 -x 4500 -y 8833 -W 1200 -H 1050 -png "$PDF" /tmp/pcb-crops/area7308
ffmpeg -hide_banner -loglevel error -i /tmp/pcb-crops/area7308-2.png \
  -vf "drawbox=x=355:y=350:w=55:h=55:color=red@1:t=4,drawtext=fontfile=$FONT:text='TP7308 RX':x=420:y=335:fontsize=42:fontcolor=red" \
  -frames:v 1 "$OUT/haydn-TP7308-closeup.png" -y

# Full top-side layout with TP7307 marked
pdftoppm -f 1 -l 1 -r 300 -png "$PDF" /tmp/pcb-crops/topfull
ffmpeg -hide_banner -loglevel error -i /tmp/pcb-crops/topfull-1.png \
  -vf "drawbox=x=1295:y=2255:w=35:h=35:color=red@1:t=4,drawtext=fontfile=$FONT:text='TP7307':x=1335:y=2245:fontsize=34:fontcolor=red" \
  -frames:v 1 "$OUT/haydn-PCB-top-TP7307.png" -y

# Full bottom-side layout with TP7308 marked
pdftoppm -f 2 -l 2 -r 300 -png "$PDF" /tmp/pcb-crops/botfull
ffmpeg -hide_banner -loglevel error -i /tmp/pcb-crops/botfull-2.png \
  -vf "drawbox=x=1200:y=2280:w=35:h=35:color=red@1:t=4,drawtext=fontfile=$FONT:text='TP7308':x=1240:y=2270:fontsize=34:fontcolor=red" \
  -frames:v 1 "$OUT/haydn-PCB-bottom-TP7308.png" -y

ls -lh "$OUT"/haydn-TP7307-closeup.png "$OUT"/haydn-TP7308-closeup.png "$OUT"/haydn-PCB-top-TP7307.png "$OUT"/haydn-PCB-bottom-TP7308.png
