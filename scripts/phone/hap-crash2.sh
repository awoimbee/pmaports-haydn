#!/bin/sh
dmesg | sed -n '/Unable to handle kernel NULL pointer/,/end trace/p'
