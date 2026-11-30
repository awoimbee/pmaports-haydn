#!/bin/sh
echo '=== ath11k firmware on device'
find /lib/firmware/ath11k -maxdepth 3 2>/dev/null | head -20
echo
echo '=== sizes'
ls -l /lib/firmware/ath11k/WCN6855/hw2.0/ 2>&1
echo
echo '=== regdb wherever it is'
ls -l /lib/firmware/ath11k/regdb.bin /lib/firmware/regdb.bin 2>&1
