#!/bin/sh
cp /usr/share/alsa/ucm2/Xiaomi/Mi11i/HiFi.conf /tmp/HiFi.conf.pkg
install -m644 /tmp/HiFi-test.conf /usr/share/alsa/ucm2/Xiaomi/Mi11i/HiFi.conf
sh /tmp/pp.sh
