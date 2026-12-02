#!/bin/sh
dmesg | grep -B14 'pc : clk_core_disable' | head -30
echo '=== first warning line'
dmesg | grep -nE 'WARNING|already disabled|not enabled|unbalanced|clk_core' | head -20
