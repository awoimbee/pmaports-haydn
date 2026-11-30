#!/bin/sh
echo '=== phosh version'
phosh --version 2>&1 | head -3
echo '=== phosh schemas'
ls /usr/share/glib-2.0/schemas/ 2>/dev/null | grep -i phosh
echo '=== phosh schema keys'
gsettings list-recursively sm.puri.phosh 2>&1 | grep -iE 'panel|notch|cutout|bar|height|corner' | head -30
echo '=== all phosh keys (head)'
gsettings list-recursively sm.puri.phosh 2>&1 | head -40
echo '=== phoc version'
phoc --version 2>&1 | head -2
echo '=== screen layout'
wlr-randr 2>&1 | head -20
