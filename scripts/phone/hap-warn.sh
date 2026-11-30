#!/bin/sh
dmesg | grep -n -B3 -A30 'WARNING' | tail -80
