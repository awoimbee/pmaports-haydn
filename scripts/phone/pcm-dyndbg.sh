#!/bin/sh
C=/sys/kernel/debug/dynamic_debug/control
[ -w "$C" ] || { echo 'no dynamic debug'; exit 1; }
for pat in 'sound/soc/soc-pcm.c' 'sound/soc/qcom/sm8250.c' 'sound/soc/qcom/qdsp6/q6asm-dai.c' 'sound/soc/qcom/common.c' 'sound/core/pcm_native.c' 'sound/soc/soc-dai.c'; do
  echo "file $pat +p" > "$C" 2>/dev/null
done
dmesg -C
aplay -D hw:0,0 /tmp/t.wav 2>&1 | tail -1
sleep 1
dmesg | grep -iE 'asoc|pcm|dai|sm8250|error|invalid' | tail -40
