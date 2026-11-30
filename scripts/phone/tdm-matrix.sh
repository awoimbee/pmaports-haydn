#!/bin/sh
amixer -c 0 cset "name='TERT_TDM_RX_0 Audio Mixer MultiMedia1'" 1 >/dev/null 2>&1
amixer -c 0 cset "name='TERT_TDM_RX_0 Audio Mixer MultiMedia2'" 1 >/dev/null 2>&1
for dev in 0 1; do
  for fmt in S16_LE S24_LE; do
    dmesg -C
    echo "--- hw:0,$dev $fmt"
    timeout 6 aplay -D hw:0,$dev -f $fmt -r 48000 -c 2 -d 1 /dev/zero 2>&1 | tail -2
    dmesg | grep -viE 'cs35l41|DBG3' | tail -4
  done
done
amixer -c 0 cset "name='TERT_TDM_RX_0 Audio Mixer MultiMedia1'" 0 >/dev/null 2>&1
amixer -c 0 cset "name='TERT_TDM_RX_0 Audio Mixer MultiMedia2'" 0 >/dev/null 2>&1
echo '=== params of hw:0,0'
aplay -D hw:0,0 --dump-hw-params /dev/zero 2>&1 | head -25
