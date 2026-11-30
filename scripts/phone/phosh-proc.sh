#!/bin/sh
echo '=== process tree'
ps -eo pid,ppid,user,args | grep -E 'greetd|phosh|phoc|phrog' | grep -v grep
echo '=== pam greetd'
grep -n 'pam_env' /etc/pam.d/greetd 2>/dev/null
echo '=== grep env in phosh process'
for p in $(pgrep -x phoc; pgrep -f phosh-session; pgrep -f 'phosh'); do
  echo "--- $p $(tr '\0' ' ' < /proc/$p/cmdline | cut -c1-60)"
  tr '\0' '\n' < /proc/$p/environ 2>/dev/null | grep -iE 'GMOBILE|PHOSH' | head -3
done
