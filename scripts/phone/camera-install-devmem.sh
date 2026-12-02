#!/bin/sh
apk add busybox-extras 2>&1 | tail -3
which devmem devmem2 2>&1
ls -l /dev/mem 2>&1
