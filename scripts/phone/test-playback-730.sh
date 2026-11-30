#!/bin/sh
echo '=== playback test: 3 s of 440 Hz on the speaker, then the earpiece'
command -v speaker-test >/dev/null && echo 'speaker-test present' || echo 'no speaker-test'
command -v aplay >/dev/null && echo 'aplay present' || echo 'no aplay'

echo
echo '--- speaker-test (default device, 3 s)'
timeout 6 speaker-test -c 2 -t sine -f 440 -l 1 2>&1 | tail -6

echo
echo '--- dmesg tail after playback'
dmesg | tail -15
