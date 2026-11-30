#!/bin/sh
mkdir -p /etc/systemd/system/hexagonrpcd-sdsp.service.d
cat > /etc/systemd/system/hexagonrpcd-sdsp.service.d/10-fw-dir.conf <<'EOF'
[Service]
ExecStart=
ExecStart=/usr/bin/hexagonrpcd -f /dev/fastrpc-sdsp -d sdsp -s -R /usr/share/qcom/sm8350/xiaomi/haydn/
EOF
systemctl daemon-reload
systemctl restart hexagonrpcd-sdsp.service
sleep 6
systemctl is-active hexagonrpcd-sdsp.service
journalctl -u hexagonrpcd-sdsp.service -n 30 --no-pager 2>&1 | tail -25
echo '=== iio'
for d in /sys/bus/iio/devices/iio:device*; do [ -e "$d" ] && echo "$d: $(cat $d/name 2>/dev/null)"; done
