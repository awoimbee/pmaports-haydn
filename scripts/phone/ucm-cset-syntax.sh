#!/bin/sh
grep -rn 'cset' /usr/share/alsa/ucm2/Qualcomm/sm8250/ 2>/dev/null | head -6
grep -rn 'cset' /usr/share/alsa/ucm2/codecs/qcom-lpass/va-macro/*.conf 2>/dev/null | head -4
grep -rn 'cset' /usr/share/alsa/ucm2/HDA/*.conf 2>/dev/null | head -3
