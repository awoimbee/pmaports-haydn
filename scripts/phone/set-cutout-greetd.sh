#!/bin/sh
mkdir -p /etc/systemd/system/greetd.service.d
cat > /etc/systemd/system/greetd.service.d/90-haydn-cutout.conf <<'EOF'
[Service]
# libgmobile has no xiaomi,haydn panel data yet.  The Mi 11i punch-hole is
# identical to the Redmi Note 10 Pro (xiaomi,sweet): 1080x2400, 49 px circle
# centred at (540, 51.75).  Use that panel so phosh shifts the clock out of
# the hole.  Remove once gmobile ships xiaomi,haydn.json.
Environment=GMOBILE_DT_COMPATIBLES=xiaomi,sweet
EOF
systemctl daemon-reload
systemctl restart greetd.service
sleep 8
systemctl status greetd.service --no-pager 2>&1 | head -6
pgrep -af 'phoc|phosh' | head -4
for p in $(pgrep -x phoc); do
  echo "--- env of phoc $p"
  tr '\0' '\n' < /proc/$p/environ 2>/dev/null | grep -i GMOBILE
done
