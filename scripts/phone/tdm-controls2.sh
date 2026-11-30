#!/bin/sh
echo '=== TERT Audio Mixer controls'
amixer -c 0 controls 2>/dev/null | grep -i 'TERT' | grep -i 'Audio Mixer' | head -20
echo
echo '=== all TERT playback-ish controls'
amixer -c 0 controls 2>/dev/null | grep -i 'TERT_TDM' | head -40
