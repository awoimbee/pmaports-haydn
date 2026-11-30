#!/bin/sh
echo '=== valid modes (pon)'
cat /sys/kernel/reboot/mode
echo '=== set bootloader mode and reboot'
echo bootloader > /sys/kernel/reboot/mode
cat /sys/kernel/reboot/mode
sync
reboot
