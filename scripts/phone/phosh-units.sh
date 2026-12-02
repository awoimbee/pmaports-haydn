#!/bin/sh
echo '=== system units'
systemctl list-units --all --no-pager 2>/dev/null | grep -i phosh
echo '=== user units (user 10000)'
runuser -u user -- env XDG_RUNTIME_DIR=/run/user/10000 systemctl --user list-units --all --no-pager 2>&1 | grep -i phosh
echo '=== phosh pid'
pgrep -a phosh
