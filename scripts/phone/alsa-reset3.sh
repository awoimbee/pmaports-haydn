#!/bin/sh
cp -a /var/lib/alsa/asound.state /root/asound.state.bad2-$(date +%H%M)
systemctl mask --runtime alsa-restore.service 2>&1 | tail -1
rm -f /var/lib/alsa/asound.state
sync
echo "rebooting with no saved mixer state"
systemctl reboot
