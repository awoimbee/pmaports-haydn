#!/bin/sh
export XDG_RUNTIME_DIR=/run/user/10000
timeout 12 ssccli --debug --sensor accelerometer --timeout 6 2>&1 | grep -iE 'sensor|name|mount|accel' | head -40
