#!/bin/sh
set -e
H=/home/user
install -d -m 700 -o user -g user $H/.ssh
touch $H/.ssh/authorized_keys
add() { grep -qF "$1" $H/.ssh/authorized_keys || echo "$1" >> $H/.ssh/authorized_keys; }
#    add "<YOUR_SSH_PUBKEY>"   # e.g. from ~/.ssh/id_ed25519.pub
#    add "<YOUR_SSH_PUBKEY>"   # e.g. from ~/.ssh/id_ed25519.pub
chown user:user $H/.ssh/authorized_keys
chmod 600 $H/.ssh/authorized_keys
ls -la $H/.ssh
cut -c1-40,90- $H/.ssh/authorized_keys
echo "== policy"; grep -vE '^\s*(#|$)' /etc/ssh/sshd_config.d/50-postmarketos-ui-policy.conf
echo "== mdns"; pgrep -a avahi-daemon | head -1 || echo "no avahi"; hostname
