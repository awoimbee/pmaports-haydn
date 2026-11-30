#!/bin/sh
echo '=== panel'
dmesg | grep -i -E 'ea8079|samsung.*panel|drm.*dsi|msm_dpu' | tail -6
echo
echo '=== drm modes'
for m in /sys/class/drm/card0-DSI-1/modes; do [ -e "$m" ] && cat "$m"; done
echo
echo '=== backlight'
cat /sys/class/backlight/*/{max_brightness,brightness,actual_brightness} 2>/dev/null
echo
echo '=== screenshot tools'
for t in grim fbgrab scrot; do printf '%-8s %s\n' "$t" "$(command -v $t || echo -)"; done
echo
echo '=== direct playback to hw:0,0 (2 s)'
speaker-test -D hw:0,0 -c 2 -t sine -f 440 -l 1 2>&1 | tail -4
echo
echo '=== mixer state for the speaker path'
amixer -c 0 sget 'RX WSA RX0 Mixer' 2>/dev/null | tail -3
amixer -c 0 cget numid=1 2>/dev/null | head -4
