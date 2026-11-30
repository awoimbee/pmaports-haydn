#!/bin/sh
for t in i2ctransfer i2cget i2cdetect; do command -v $t || echo "$t missing"; done
ls -l /dev/i2c-* 2>&1 | head
