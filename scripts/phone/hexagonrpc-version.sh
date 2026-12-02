#!/bin/sh
systemctl stop hexagonrpcd-sdsp 2>/dev/null
systemctl disable hexagonrpcd-sdsp 2>/dev/null
echo '=== package version and candidates'
apk info -v hexagonrpcd 2>&1
apk policy hexagonrpcd 2>&1
echo '=== repo'
cat /etc/apk/repositories
echo '=== search'
apk search -x hexagonrpc 2>&1
echo '=== pmos release'
cat /etc/os-release | head -6
