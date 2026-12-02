#!/bin/sh
echo "== kernel"; uname -v; cut -d' ' -f1 /proc/uptime
echo "== dt haptics"; cat /proc/device-tree/soc@0/spmi@c440000/pmic@3/haptics@f000/compatible 2>/dev/null; echo
find /proc/device-tree -name 'haptics@*' -exec cat {}/compatible \; 2>/dev/null; echo
echo "== modules"; lsmod | grep -E 'pm8350b|haptics|qcom_q6v5_pas|ath11k' | cut -c1-60
ls /lib/modules/7.3.0 | head -4
echo "== input"; grep -h -A1 -E 'pm8350b|FocalTech' /proc/bus/input/devices | grep -E 'Name|Handlers'
echo "== remoteproc"; for r in /sys/class/remoteproc/*; do echo "$(cat $r/name) $(cat $r/state)"; done
echo "== audio"; cat /proc/asound/cards | head -2
echo "== wifi/bt"; ip -br link | grep -E 'wlan|wlp' ; ls /sys/class/bluetooth 2>/dev/null
echo "== errors"; dmesg | grep -iE 'cs35l41|hci_qca|ath11k|focaltech|pm8350b|q6afe' | grep -iE 'error|fail|unknown|timeout|defer' | tail -10
echo "== failed units"; systemctl --failed --no-legend | head
