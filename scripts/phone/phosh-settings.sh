#!/bin/sh
export XDG_RUNTIME_DIR=/run/user/10000
echo '=== phosh schemas'
runuser -u user -- env XDG_RUNTIME_DIR=$XDG_RUNTIME_DIR gsettings list-schemas 2>/dev/null | grep -i phosh
echo '=== all rotation-related keys'
runuser -u user -- env XDG_RUNTIME_DIR=$XDG_RUNTIME_DIR sh -c 'for s in $(gsettings list-schemas | grep -i phosh); do gsettings list-recursively $s; done' 2>/dev/null | grep -iE 'rot|orient|sensor' | head -20
echo '=== schema files'
ls /usr/share/glib-2.0/schemas/ | grep -i phosh
