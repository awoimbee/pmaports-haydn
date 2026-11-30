#!/bin/bash
set -e
ffmpeg -hide_banner -loglevel error -i /tmp/pcb-crops/r7303-2.png \
  -vf "drawbox=x=300:y=425:w=220:h=90:color=red@1:t=5,drawtext=fontfile=/usr/share/fonts/truetype/DejaVuSans-Bold.ttf:text='R7303 TX':x=300:y=370:fontsize=38:fontcolor=red,drawbox=x=635:y=405:w=230:h=235:color=blue@1:t=4,drawtext=fontfile=/usr/share/fonts/truetype/DejaVuSans-Bold.ttf:text='TP7308 RX':x=880:y=395:fontsize=38:fontcolor=blue" \
  -frames:v 1 /mnt/c/Users/Arthur/Documents/haydn-R7303-TX-bottom.png -y
ls -lh /mnt/c/Users/Arthur/Documents/haydn-R7303-TX-bottom.png
