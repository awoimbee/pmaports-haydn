#!/bin/sh
for c in 'TX DEC0 MUX' 'TX DEC1 MUX' 'TX DEC2 MUX' 'TX DEC3 MUX' \
         'TX DMIC MUX0' 'TX DMIC MUX1' 'TX DMIC MUX2' 'TX DMIC MUX3' \
         'VA DEC0 MUX' 'VA DEC1 MUX' 'VA DMIC MUX0' 'VA DMIC MUX1' \
         'ADC1 Volume' 'TX SWR_ADC0' 'TX SWR_DMIC0'; do
  echo "--- $c"
  amixer -c 0 sget "$c" 2>&1 | tail -4
done
echo
echo '=== relevant LPI gpio state (pinctrl-lpass)'
for g in 6 7 8 9 12 13; do printf 'gpio%s: ' $g; cat /sys/kernel/debug/pinctrl/*/pinconf-groups 2>/dev/null | head -0; done
mount | grep -q debugfs || mount -t debugfs none /sys/kernel/debug 2>/dev/null
grep -A3 'pin 6 \|pin 7 \|pin 8 \|pin 9 \|pin 12 \|pin 13 ' /sys/kernel/debug/pinctrl/33c0000.pinctrl-pinctrl-lpass-lpi/pinconf-pins 2>/dev/null | head -40
ls /sys/kernel/debug/pinctrl/ 2>&1
