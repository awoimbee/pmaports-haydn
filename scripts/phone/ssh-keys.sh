#!/bin/sh
set -e
H=/home/user
install -d -m 700 -o user -g user $H/.ssh
touch $H/.ssh/authorized_keys
add() { grep -qF "$1" $H/.ssh/authorized_keys || echo "$1" >> $H/.ssh/authorized_keys; }
add "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAINc2ZAOtffDJir7E1Mbgh7XwTeDv1X6SiGH7UNpfR7TT awoimbee@synopsys.com"
add "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIAORyQmpR0/Qpzn334iBbU+lb5x7ARKQNKBX5VI7mka+ arthur.woimbee@gmail.com"
chown user:user $H/.ssh/authorized_keys
chmod 600 $H/.ssh/authorized_keys
ls -la $H/.ssh
cut -c1-40,90- $H/.ssh/authorized_keys
echo "== policy"; grep -vE '^\s*(#|$)' /etc/ssh/sshd_config.d/50-postmarketos-ui-policy.conf
echo "== mdns"; pgrep -a avahi-daemon | head -1 || echo "no avahi"; hostname
