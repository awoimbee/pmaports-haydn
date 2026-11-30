#!/bin/sh
echo '=== audio server'
for s in pipewire wireplumber pulseaudio; do
  printf '%-12s %s\n' "$s" "$(systemctl is-active $s 2>/dev/null)"
done
systemctl --user -M user@1000.service is-active pipewire 2>/dev/null || true
echo
echo '=== tools'
for t in pw-play paplay pw-record arecord pactl wpctl; do
  printf '%-10s %s\n' "$t" "$(command -v $t || echo -)"
done
echo
echo '=== user session'
loginctl list-sessions 2>/dev/null | head
echo
echo '=== generate a test wav and play it through the server'
speaker-test -c 2 -t sine -f 440 -l 1 -w /tmp/tone.wav >/dev/null 2>&1
ls -l /tmp/tone.wav 2>/dev/null
su - user -c 'XDG_RUNTIME_DIR=/run/user/1000 pw-play /tmp/tone.wav' 2>&1 | head -5
echo "exit=$?"
echo
echo '=== wpctl status (short)'
su - user -c 'XDG_RUNTIME_DIR=/run/user/1000 wpctl status' 2>&1 | head -20
