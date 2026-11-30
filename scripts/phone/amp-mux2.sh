#!/bin/sh
amixer -c 0 cget "name='SPK PCM Source'"
echo '--- set 1'
amixer -c 0 cset "name='SPK PCM Source'" 1
amixer -c 0 cget "name='SPK PCM Source'"
echo '--- set ASP'
amixer -c 0 cset "name='SPK PCM Source'" "ASP"
amixer -c 0 cget "name='SPK PCM Source'"
