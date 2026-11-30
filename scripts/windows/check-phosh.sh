echo '== uptime'
uptime
echo '== units'
systemctl is-active greetd phosh phoc 2>&1
echo '== failed units'
systemctl --no-pager --failed 2>&1 | head -20
echo '== processes'
pgrep -a -f 'phosh|phoc|greetd' 2>&1
echo '== drm'
cat /sys/class/drm/card0-DSI-1/status 2>&1
cat /sys/class/drm/card0-DSI-1/modes 2>&1 | head -3
echo '== input'
ls -l /dev/input/ 2>&1
echo '== dmesg'
dmesg 2>&1 | grep -i -E 'ea8079|focaltech|dsi|dpu|adreno|msm' | tail -25
echo '== greetd log'
journalctl -b -u greetd --no-pager 2>&1 | tail -40
