#!/bin/sh
# Clean up the probe copies, keep the real layout.
rm -rf /usr/share/alsa/ucm2/conf.d/snd-sm8250 /usr/share/alsa/ucm2/conf.d/platform-sound \
       /usr/share/alsa/ucm2/conf.d/sound /usr/share/alsa/ucm2/conf.d/X11i \
       "/usr/share/alsa/ucm2/Xiaomi Mi 11i" /usr/share/alsa/ucm2/conf.virt.d/X11i.conf
rm -f /usr/share/alsa/ucm2/conf.d/sm8250/sm8250.conf /usr/share/alsa/ucm2/conf.d/sm8250/X11i.conf
ls -l /usr/share/alsa/ucm2/conf.d/sm8250/
ls -l /usr/share/alsa/ucm2/Xiaomi/Mi11i/
sync
systemctl reboot
