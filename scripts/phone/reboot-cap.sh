#!/bin/sh
echo '=== reboot mode support'
ls /sys/kernel/reboot 2>/dev/null
cat /sys/kernel/reboot/mode 2>/dev/null
echo '=== pon'
ls /sys/class/... 2>/dev/null
cat /proc/cmdline
echo '=== slot marker'
tr ' ' '\n' < /proc/cmdline | grep slot
