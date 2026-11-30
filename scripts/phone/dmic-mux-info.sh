#!/bin/sh
amixer -c 0 cget "name='VA DMIC MUX0'" 2>&1 | head -12
amixer -c 0 cget "name='VA DEC0 MUX'" 2>&1 | head -8
