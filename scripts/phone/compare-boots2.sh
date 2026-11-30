#!/bin/sh
echo '=== 7.3.0 clk warning, full context'
journalctl -b 0 -k -o cat 2>/dev/null | grep -n -A25 'WARNING: drivers/clk/clk.c' | head -40
echo
echo '=== same warning on 7.2.0 boots?'
for b in -1 -2 -3 -4; do
  printf 'boot %s: %s\n' "$b" "$(journalctl -b $b -k -o cat 2>/dev/null | grep -c 'WARNING: drivers/clk/clk.c')"
done
echo
echo '=== qcom_q6v5_pas lines on 7.2.0 (sample)'
journalctl -b -1 -k -o cat 2>/dev/null | grep -i 'q6v5_pas' | head -5
echo '...'
journalctl -b -1 -k -o cat 2>/dev/null | grep -i 'q6v5_pas' | tail -3
echo
echo '=== and on 7.3.0'
journalctl -b 0 -k -o cat 2>/dev/null | grep -i -E 'qcom_q6v5_pas|remoteproc' | head -8
echo
echo '=== pmic-glink device link failures on 7.2.0'
journalctl -b -1 -k -o cat 2>/dev/null | grep -c 'Failed to create device link'
