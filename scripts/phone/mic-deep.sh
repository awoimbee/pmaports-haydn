#!/bin/sh
echo '=== regmap names'
for d in /sys/kernel/debug/regmap/*; do printf '%s: ' "$(basename $d)"; cat $d/name 2>/dev/null; echo; done
echo
echo '=== asoc debug'
ls /sys/kernel/debug/asoc 2>&1
ls /sys/kernel/debug/asoc/cards 2>&1
find /sys/kernel/debug/asoc -maxdepth 2 -type d 2>/dev/null | head -20
echo
echo '=== components runtime'
for d in /sys/bus/platform/devices/3370000.codec /sys/bus/platform/devices/audio-codec; do
  echo "$d: $(cat $d/power/runtime_status 2>&1) ctrl=$(cat $d/power/control 2>&1)"
done
echo
echo '=== long capture DMIC2, per-second rms'
amixer -c 0 cset "name='MultiMedia3 Mixer VA_CODEC_DMA_TX_0'" 1 >/dev/null
amixer -c 0 cset "name='VA DEC0 MUX'" VA_DMIC >/dev/null
amixer -c 0 cset "name='VA_AIF1_CAP Mixer DEC0'" 1 >/dev/null
amixer -c 0 cset "name='VA DMIC MUX0'" DMIC2 >/dev/null
arecord -D hw:0,2 -f S16_LE -c 1 -r 48000 -d 8 /tmp/long.wav 2>/dev/null
amixer -c 0 cset "name='VA_AIF1_CAP Mixer DEC0'" 0 >/dev/null
amixer -c 0 cset "name='MultiMedia3 Mixer VA_CODEC_DMA_TX_0'" 0 >/dev/null
python3 - <<'PY'
import wave, struct, math
w=wave.open('/tmp/long.wav'); n=w.getnframes(); d=w.readframes(n); n=len(d)//2
v=struct.unpack('<%dh'%n, d[:2*n])
for i in range(0, n, 48000):
    seg=v[i:i+48000]
    m=sum(seg)/len(seg); ac=[x-m for x in seg]
    rms=math.sqrt(sum(x*x for x in ac)/len(ac))
    print('sec %d: mean=%.1f rms=%.1f peak=%d' % (i//48000, m, rms, max(max(ac),-min(ac))))
PY
