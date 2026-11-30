#!/bin/sh
echo '=== regulator summary (amp rails)'
grep -A2 -E 'pm8350c_l6|pm8350c_l7' /sys/kernel/debug/regulator/regulator_summary 2>/dev/null | head -20
echo
echo '=== play once (fails)'
amixer -c 0 cset "name='PRI_MI2S_RX Audio Mixer MultiMedia1'" 1 >/dev/null 2>&1
aplay -D hw:0,0 -q /tmp/t3.wav >/dev/null 2>&1
amixer -c 0 cset "name='PRI_MI2S_RX Audio Mixer MultiMedia1'" 0 >/dev/null 2>&1
echo
for d in 1-0040 1-0041; do
  echo "--- $d"
  f=/sys/kernel/debug/regmap/$d/registers
  [ -r "$f" ] || { echo 'no regmap debugfs'; continue; }
  grep -iE '^(00002014|00010010|00002c04|00002018|0000201c|00002c00|00002c08|00010014|00010018|0001001c):' "$f"
done
echo
echo '=== reset gpios'
cat /sys/kernel/debug/gpio | grep -iE 'gpio-(15|42|44|79)|gpio1[5]|gpio4[2]|gpio7[9]' | head -12
echo
echo '=== dmesg'
dmesg | grep -iE 'cs35l41|wcd938x|soundwire' | tail -12
