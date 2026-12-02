#!/bin/sh
export XDG_RUNTIME_DIR=/run/user/10000
echo '=== gsettings rotation keys'
runuser -u user -- env XDG_RUNTIME_DIR=$XDG_RUNTIME_DIR sh -c "gsettings list-recursively 2>/dev/null | grep -iE 'rotat|orient'" 2>&1 | head -20
echo '=== phosh process'
pgrep -a phosh | head -3
echo '=== phosh user journal (last 40)'
journalctl --user -b --no-pager -o cat 2>/dev/null | grep -vE 'temp.json|Tried to open' | tail -40
echo '=== iio claim errors'
journalctl -u iio-sensor-proxy -b --no-pager -o cat 2>/dev/null | grep -iE 'claim|authorized|orientation|rotate' | tail -10
