#!/bin/sh
sed -i '/^GMOBILE_DT_COMPATIBLES=/d' /etc/environment
echo '=== /etc/environment tail'
tail -3 /etc/environment
echo '=== phoc processes + env'
for p in $(pgrep -x phoc); do
  echo "--- $p $(tr '\0' ' ' < /proc/$p/cmdline | cut -c1-70)"
  tr '\0' '\n' < /proc/$p/environ 2>/dev/null | grep -i GMOBILE
done
echo '=== drop-in'
cat /etc/systemd/system/greetd.service.d/90-haydn-cutout.conf
echo '=== phosh running?'
pgrep -af '/usr/libexec/phosh$' | head -2
