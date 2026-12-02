#!/bin/sh
echo '=== phosh session'
loginctl show-session c3 -p Active -p State -p Type -p Seat -p TTY 2>&1
echo '=== polkit policy'
cat /usr/share/polkit-1/actions/net.hadess.SensorProxy.policy 2>/dev/null | grep -A8 '<action id="net.hadess.SensorProxy.claim' | head -30
echo '=== restart proxy'
systemctl restart iio-sensor-proxy
sleep 3
systemctl is-active iio-sensor-proxy
journalctl -u iio-sensor-proxy -b --no-pager -o cat 2>/dev/null | tail -5
