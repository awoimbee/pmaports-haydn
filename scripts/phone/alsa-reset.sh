#!/bin/sh
cp -a /var/lib/alsa/asound.state /root/asound.state.bad-$(date +%H%M)
ls -l /root/asound.state.*
systemctl stop alsa-state.service 2>&1 | tail -1
systemctl mask --runtime alsa-state.service 2>&1 | tail -1
rm -f /var/lib/alsa/asound.state
sync
systemctl reboot
