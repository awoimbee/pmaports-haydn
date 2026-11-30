#!/bin/sh
for c in "SPK Digital PCM Volume" "RCV Digital PCM Volume" "SPK Analog PCM Volume" "RCV Analog PCM Volume" "SPK Boost Converter Peak Current" ; do
  echo "--- $c"
  amixer -c 0 cget "name='$c'" 2>&1 | tail -3
done
echo '--- amp gain controls'
amixer -c 0 controls | grep -iE "name='(SPK|RCV).*(Volume|Gain)'"
