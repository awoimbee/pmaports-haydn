#!/bin/sh
echo "== wlan"; ip -4 -br addr show wlan0; iw dev wlan0 link 2>/dev/null | grep -E 'SSID|Connected' ; nmcli -t -f NAME,DEVICE,TYPE con show --active 2>/dev/null
echo "== sshd"; pgrep -a sshd | head -3; ss -ltnp 2>/dev/null | grep ':22 ' || netstat -ltn 2>/dev/null | grep ':22 '
ls /etc/ssh/sshd_config.d/ 2>/dev/null; grep -hvE '^\s*(#|$)' /etc/ssh/sshd_config /etc/ssh/sshd_config.d/*.conf 2>/dev/null | head -20
echo "== user ssh dir"; ls -la /home/user/.ssh 2>&1
echo "== firewall"; nft list ruleset 2>/dev/null | grep -nE 'dport (22|ssh)|iifname|policy' | head -20
ls /etc/nftables.d/ 2>/dev/null
