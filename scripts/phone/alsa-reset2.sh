#!/bin/sh
systemctl cat alsa-state.service 2>/dev/null | grep -E 'Exec|Condition' 
systemctl cat alsa-restore.service 2>/dev/null | grep -E 'Exec|Condition'
diff <(sed 's/[[:space:]]*$//' /root/asound.state.bad-2145) <(sed 's/[[:space:]]*$//' /var/lib/alsa/asound.state) >/dev/null && echo "state identical to backup" || echo "state differs from backup"
