#!/bin/sh
strace -f -e trace=openat,ioctl aplay -D hw:0,0 /tmp/t.wav 2>&1 | grep -E 'pcmC0D0p|SNDRV_PCM|EINVAL|EBUSY|ENODEV' | tail -25
echo '=== alsa conf files'
ls -l /etc/asound.conf /root/.asoundrc /home/user/.asoundrc 2>&1
cat /etc/asound.conf 2>/dev/null | head -20
echo '=== aplay default'
aplay /tmp/t.wav 2>&1 | tail -2
