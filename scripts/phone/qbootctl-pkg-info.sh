#!/bin/sh
echo '=== repos'
cat /etc/apk/repositories
echo
echo '=== qbootctl packages'
apk info | grep -i qbootctl
echo
echo '=== contents of qbootctl-systemd'
apk info -L qbootctl-systemd 2>&1
echo
echo '=== version'
apk info -e qbootctl-systemd 2>&1
