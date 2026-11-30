#!/bin/sh
awk '/device: 3370000.codec/{f=1} f{print} f&&/^device: /&&!/3370000.codec/&&NR>1{c++; if(c>1) exit}' /sys/kernel/debug/pinctrl/pinctrl-handles | head -60
