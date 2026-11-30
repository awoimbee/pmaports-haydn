#!/bin/sh
ls /sys/kernel/debug/regmap/ | grep -iE '33|va|tx|rx|codec'
echo '=== 3370000 dirs'
ls /sys/kernel/debug/regmap/3370000.codec* 2>&1
echo
echo '=== capture while dumping VA registers'
amixer -c 0 cset "name='MultiMedia3 Mixer VA_CODEC_DMA_TX_0'" 1 >/dev/null
amixer -c 0 cset "name='VA DEC0 MUX'" VA_DMIC >/dev/null
amixer -c 0 cset "name='VA_AIF1_CAP Mixer DEC0'" 1 >/dev/null
amixer -c 0 cset "name='VA DMIC MUX0'" DMIC0 >/dev/null
arecord -D hw:0,2 -f S16_LE -c 1 -r 48000 -d 4 /tmp/va4.wav 2>/dev/null &
AR=$!
sleep 1.5
for d in /sys/kernel/debug/regmap/3370000.codec*; do
  echo "--- $d"
  grep -E '^0000084:|^0000088:|^000008c:|^0000090:|^0000094:|^0000080:|^0000000:' $d/registers 2>&1
done
echo '=== pinctrl while capturing'
grep -A1 'device: 3370000.codec current state' /sys/kernel/debug/pinctrl/pinctrl-handles
wait $AR
echo '=== levels'
python3 - <<'PY'
import wave, struct
w = wave.open('/tmp/va4.wav'); n = w.getnframes(); d = w.readframes(n)
n = len(d)//2; v = struct.unpack('<%dh' % n, d[:2*n])
blk = 12000
print('peak', max(max(v), -min(v)), 'blocks', [max(max(v[i:i+blk]), -min(v[i:i+blk])) for i in range(0,n,blk)])
PY
amixer -c 0 cset "name='VA_AIF1_CAP Mixer DEC0'" 0 >/dev/null
amixer -c 0 cset "name='MultiMedia3 Mixer VA_CODEC_DMA_TX_0'" 0 >/dev/null
