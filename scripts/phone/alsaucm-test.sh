#!/bin/sh
command -v alsaucm || echo 'no alsaucm'
echo '=== list verbs X11i'
alsaucm -c X11i list verbs 2>&1 | head -20
echo '=== list verbs sm8250'
alsaucm -c sm8250 list verbs 2>&1 | head -10
echo '=== set verb + list devices'
alsaucm -c X11i set _verb HiFi 2>&1 | head -5
alsaucm -c X11i list devices 2>&1 | head -20
echo '=== verbose'
alsaucm -c X11i set _verb HiFi 2>&1 | tail -5
