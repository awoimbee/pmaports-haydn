#!/bin/sh
echo '=== user open card test'
runuser -u user -- arecord -D hw:0,0 -f S16_LE -r 48000 -c 1 -d 1 /tmp/usertest.wav 2>&1 | tail -2
ls -l /tmp/usertest.wav 2>&1
echo '=== add audio group'
addgroup user audio 2>&1 | tail -1
id user
echo '=== acl'
getfacl /dev/snd/controlC0 2>&1 | head -12
