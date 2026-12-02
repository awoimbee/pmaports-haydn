#!/bin/sh
apk add strace 2>&1 | tail -2
strace -f -e trace=openat,newfstatat,stat alsaucm -c hw:0 list verbs 2>&1 | grep -iE 'ucm2|\.conf' | head -40
