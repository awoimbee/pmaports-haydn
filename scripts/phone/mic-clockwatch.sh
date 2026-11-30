#!/bin/sh
amixer -c 0 cset "name='MultiMedia3 Mixer VA_CODEC_DMA_TX_0'" 1 >/dev/null
amixer -c 0 cset "name='VA DEC0 MUX'" VA_DMIC >/dev/null
amixer -c 0 cset "name='VA_AIF1_CAP Mixer DEC0'" 1 >/dev/null
amixer -c 0 cset "name='VA DMIC MUX0'" DMIC2 >/dev/null
arecord -D hw:0,2 -f S16_LE -c 1 -r 48000 -d 6 /tmp/z.wav 2>/dev/null &
AR=$!
for t in 0.5 1.5 3 5; do
  sleep 1
  echo "--- t~$t"
  echo "DMIC0_CTL: $(grep '^084:' /sys/kernel/debug/regmap/3370000.codec-va_macro/registers)"
  echo "DMIC1_CTL: $(grep '^088:' /sys/kernel/debug/regmap/3370000.codec-va_macro/registers)"
  echo "DMIC_CFG : $(grep '^094:' /sys/kernel/debug/regmap/3370000.codec-va_macro/registers)"
  echo "DEC cfg1 : $(grep '^104:' /sys/kernel/debug/regmap/3370000.codec-va_macro/registers)"
  echo "DEC path : $(grep '^400:' /sys/kernel/debug/regmap/3370000.codec-va_macro/registers)"
  echo "pinctrl  : $(grep 'device: 3370000.codec current state' /sys/kernel/debug/pinctrl/pinctrl-handles)"
done
wait $AR
amixer -c 0 cset "name='VA_AIF1_CAP Mixer DEC0'" 0 >/dev/null
amixer -c 0 cset "name='MultiMedia3 Mixer VA_CODEC_DMA_TX_0'" 0 >/dev/null
python3 - <<'PY'
import wave, struct
w=wave.open('/tmp/z.wav'); n=w.getnframes(); d=w.readframes(n); n=len(d)//2
v=struct.unpack('<%dh'%n, d[:2*n])
print('blocks:', [max(max(v[i:i+24000]),-min(v[i:i+24000])) for i in range(0,n,24000)])
PY
