#!/bin/sh
echo '=== greetd config'
cat /etc/phrog/greetd-config.toml 2>/dev/null
echo '=== pam greetd'
cat /etc/pam.d/greetd 2>/dev/null
echo '=== other greetd configs'
ls -l /etc/phrog /etc/greetd 2>/dev/null
