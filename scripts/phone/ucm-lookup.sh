#!/bin/sh
echo '=== rb5 top conf'
cat "/usr/share/alsa/ucm2/Qualcomm/sm8250/Qualcomm-RB5-WSA8815-Speakers-DMIC0.conf" 2>&1 | head -20
echo '=== strace?'
command -v strace || echo no-strace
if command -v strace >/dev/null; then
  strace -f -e trace=openat,stat,newfstatat alsaucm -c X11i list verbs 2>&1 | grep -i ucm2 | head -30
fi
