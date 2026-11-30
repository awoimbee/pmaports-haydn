#!/bin/sh
echo '=== lpass pinctrl debugfs'
ls /sys/kernel/debug/pinctrl/ | grep 33c
echo '--- pinmux (swr pins 0-5,10,11)'
d=/sys/kernel/debug/pinctrl/33c0000.pinctrl
ls $d 2>/dev/null
grep -E 'pin (0|1|2|3|4|5|10|11) ' $d/pinmux-pins 2>/dev/null
echo
echo '=== lpass pinctrl dmesg'
dmesg | grep -i -E 'lpass-lpi|lpi-pinctrl|33c0000' | tail -6
echo
echo '=== LPASS clocks in clk_summary'
grep -i -E 'macro_vote|dcodec_vote|tx_core_mclk|rx_core' /sys/kernel/debug/clk/clk_summary 2>/dev/null | head -8
echo
echo '=== q6afe clocks present?'
ls /sys/kernel/debug/clk/ | grep -c LPASS
