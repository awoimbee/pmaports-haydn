#!/bin/sh
for c in "SPK PCM Source" "RCV PCM Source" "SPK DSP RX1 Source" "RCV DSP RX1 Source" "SPK ASP TX1 Source" "RCV ASP TX1 Source" "SPK Analog PCM Volume" "RCV Analog PCM Volume" "SPK Digital PCM Volume" "RCV Digital PCM Volume"; do
  echo "--- $c"
  amixer -c 0 cget "name='$c'" 2>&1 | tail -2
done
