#!/bin/sh
echo '=== boots'
journalctl --list-boots 2>/dev/null | tail -8
echo
echo '=== find a boot running 7.2.0'
for b in -1 -2 -3 -4 -5; do
  k=$(journalctl -b $b -k -o cat 2>/dev/null | grep -m1 -o 'Linux version [0-9.]*')
  [ -n "$k" ] && echo "$b: $k"
done
echo
echo '=== soundwire errors per boot'
for b in 0 -1 -2 -3 -4 -5; do
  n=$(journalctl -b $b -k 2>/dev/null | grep -c 'Slave 1 initialization failed')
  u=$(journalctl -b $b -k 2>/dev/null | grep -c 'read underflow')
  v=$(journalctl -b $b -k 2>/dev/null | grep -m1 -o 'Linux version [0-9.]*')
  echo "$b: $v  slave1_failures=$n underflow=$u"
done
