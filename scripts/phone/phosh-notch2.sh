#!/bin/sh
echo '=== phosh binaries'
command -v phosh phosh-session phrog 2>&1
ls /usr/bin | grep -iE 'phosh|phrog|phoc' | head
echo '=== shell schema keys'
gsettings list-recursively mobi.phosh.shell 2>&1 | grep -iE 'panel|notch|cutout|bar|height|corner|margin' | head -30
echo '=== shell all keys'
gsettings list-recursively mobi.phosh.shell 2>&1 | head -40
echo '=== phoc keys'
gsettings list-recursively mobi.phosh.phoc 2>&1 | grep -iE 'panel|notch|cutout|bar|height|corner|margin|output|scale' | head -30
echo '=== phoc all keys'
gsettings list-recursively mobi.phosh.phoc 2>&1 | head -40
