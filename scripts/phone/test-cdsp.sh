#!/bin/sh
echo '=== remoteprocs'
for r in /sys/class/remoteproc/*; do echo "$(cat $r/name): $(cat $r/state)"; done
echo
echo '=== cdsp probe'
dmesg | grep -i -E 'cdsp|a300000' | tail -8
echo
echo '=== try starting cdsp'
cd /sys/class/remoteproc
for r in /sys/class/remoteproc/*; do
  if [ "$(cat $r/name)" = "cdsp" ]; then
    echo start > $r/state 2>&1 || echo 'start failed'
    sleep 4
    echo "cdsp state: $(cat $r/state)"
  fi
done
echo
echo '=== dmesg tail'
dmesg | grep -i -E 'cdsp|adsp|slpi|q6v5_pas' | tail -12
