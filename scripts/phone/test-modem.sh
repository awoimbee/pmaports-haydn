#!/bin/sh
echo '=== modem remoteproc'
for r in /sys/class/remoteproc/*; do echo "$r: $(cat $r/name) $(cat $r/state)"; done
echo
echo '=== try to boot the modem explicitly'
echo start > /sys/class/remoteproc/remoteproc1/state 2>&1 || echo 'start failed'
sleep 5
cat /sys/class/remoteproc/remoteproc1/state
echo
echo '=== dmesg modem/mpss'
dmesg | grep -i -E 'modem|mpss|q6v5' | tail -20
echo
echo '=== ipa'
dmesg | grep -i ipa | tail -8
ls /sys/bus/platform/drivers/ | grep -i ipa
echo
echo '=== qrtr'
ls /sys/bus/qrtr/devices 2>/dev/null || echo 'no qrtr bus'
