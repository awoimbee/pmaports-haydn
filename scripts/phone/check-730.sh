#!/bin/sh
echo '=== kernel / display / touch / audio on 7.3.0'
uname -r
echo
echo '--- panel / dsi'
dmesg | grep -i -E 'ea8079|dsi|msm_dpu|dpu|panel' | tail -8
echo
echo '--- touchscreen'
ls /sys/class/input/ 2>/dev/null | tr '\n' ' '; echo
for d in /sys/class/input/event*; do
  n=$(cat "$d/device/name" 2>/dev/null)
  [ -n "$n" ] && echo "  $(basename $d): $n"
done
dmesg | grep -i -E 'focaltech|fts' | tail -5
echo
echo '--- gpu'
ls /sys/class/drm/ 2>/dev/null | tr '\n' ' '; echo
dmesg | grep -i -E 'msm|adreno|gpu' | tail -6
echo
echo '--- audio'
cat /proc/asound/cards
ls /sys/bus/soundwire/devices/ 2>/dev/null | tr '\n' ' '; echo
dmesg | grep -i -E 'wcd938|swr|soundwire|sm8250|lpass' | tail -10
echo
echo '--- flash led'
ls /sys/class/leds/
echo "  brightness=$(cat /sys/class/leds/white:flash-0/brightness 2>/dev/null) max=$(cat /sys/class/leds/white:flash-0/max_brightness 2>/dev/null)"
echo
echo '--- modules that matter'
lsmod | grep -E 'ipa|q6v5_pas|qcom_pas' || true
echo
echo '--- 7.3.0-only errors'
dmesg | grep -i -E 'error|fail|timeout|WARNING|Call trace' | grep -v -i 'btf' | tail -25
