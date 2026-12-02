#!/bin/sh
C=/sys/kernel/debug/dynamic_debug/control
for f in sound/soc/soc-pcm.c sound/soc/qcom/qdsp6/q6asm-dai.c sound/soc/qcom/qdsp6/q6apm-dai.c sound/soc/qcom/qdsp6/q6afe-dai.c sound/soc/qcom/sm8250.c sound/soc/codecs/lpass-va-macro.c sound/soc/qcom/sdw.c; do
	echo "file $f +p" > $C 2>/dev/null
done
dmesg -C
sh /tmp/pp.sh | grep -E "Managed to open|Error opening" 
echo "== kernel"
dmesg | grep -vE 'try BE|find BE for widget' | grep -iE 'MultiMedia3|VA_CODEC|error|fail|invalid|-22|no backend|busy|state' | head -30
for f in sound/soc/soc-pcm.c sound/soc/qcom/qdsp6/q6asm-dai.c sound/soc/qcom/qdsp6/q6apm-dai.c sound/soc/qcom/qdsp6/q6afe-dai.c sound/soc/qcom/sm8250.c sound/soc/codecs/lpass-va-macro.c sound/soc/qcom/sdw.c; do
	echo "file $f -p" > $C 2>/dev/null
done
