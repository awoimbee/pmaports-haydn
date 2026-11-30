#!/bin/sh
mount | grep -q 'debugfs on /sys/kernel/debug' || mount -t debugfs none /sys/kernel/debug
echo '=== BBCLK clocks'
grep -iE 'bb_clk|ln_bb' /sys/kernel/debug/clk/clk_summary 2>/dev/null | head -20
echo
echo '=== regulators (1.8V / nfc consumers)'
grep -iE 'nfc|sn100|1p8|1\.8' /sys/kernel/debug/regulator/regulator_summary 2>/dev/null | head -30
echo
echo '=== all enabled regulators'
awk 'NR<=2 || $5+0>0' /sys/kernel/debug/regulator/regulator_summary 2>/dev/null | head -40
echo
echo '=== enable nfc then check gpio/irq'
nfctool -d nfc0 -1 2>&1 | tail -2
sleep 1
grep -E 'gpio(62|63|86|87) ' /sys/kernel/debug/gpio
grep -i nxp /proc/interrupts
echo
echo '=== raw i2c read at 0x28 (bus 0)'
i2cget -y 0 0x28 0 2>&1
i2cget -y 0 0x28 0 b 2>&1
echo
echo '=== dmesg'
dmesg | grep -iE 'nfc|nxp|i2c.*88?4000' | tail -10
