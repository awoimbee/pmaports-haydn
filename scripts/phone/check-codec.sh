#!/bin/sh
echo '=== codec reset pin (gpio88) and neighbours'
grep -E 'gpio8[0-9] ' /sys/kernel/debug/gpio
echo
echo '=== wcd938x supplies (pm8350_s10 consumers)'
grep -E 'audio-codec|pm8350_s10' /sys/kernel/debug/regulator/regulator_summary | head -8
echo
echo '=== wcd938x platform device state'
ls /sys/bus/platform/devices/ | grep -i -E 'audio-codec|wcd'
d=/sys/bus/platform/devices/audio-codec
[ -e "$d" ] && { echo "driver: $(readlink -f $d/driver 2>/dev/null | xargs -r basename)"; }
echo
echo '=== soundwire master runtime pm'
for m in /sys/bus/soundwire/devices/sdw-master-*; do
  echo "$(basename $m): $(cat $m/power/runtime_status 2>/dev/null) $(cat $m/power/control 2>/dev/null)"
done
echo
echo '=== does the bus see anything? (attach attempts in dmesg)'
dmesg | grep -i -E 'sdw|slave|attach|enumeration' | tail -10
