#!/bin/sh
echo '=== sdw devices'
ls /sys/bus/soundwire/devices/ 2>&1
for d in /sys/bus/soundwire/devices/*; do
  echo "$d: status=$(cat $d/status 2>/dev/null) rt=$(cat $d/power/runtime_status 2>/dev/null) ctl=$(cat $d/power/control 2>/dev/null)"
done
echo
echo '=== force all soundwire + codec devices awake'
for d in /sys/bus/soundwire/devices/*; do echo on > $d/power/control 2>/dev/null; done
for d in /sys/bus/platform/devices/audio-codec /sys/bus/platform/devices/3370000.codec /sys/bus/platform/devices/3220000.codec; do echo on > $d/power/control 2>/dev/null; done
sleep 0.5
echo
echo '=== capture DMIC0 4s'
amixer -c 0 cset "name='MultiMedia3 Mixer VA_CODEC_DMA_TX_0'" 1 >/dev/null
amixer -c 0 cset "name='VA DEC0 MUX'" VA_DMIC >/dev/null
amixer -c 0 cset "name='VA_AIF1_CAP Mixer DEC0'" 1 >/dev/null
amixer -c 0 cset "name='VA DMIC MUX0'" DMIC0 >/dev/null
arecord -D hw:0,2 -f S16_LE -c 1 -r 48000 -d 4 /tmp/pw.wav 2>&1 | tail -2
amixer -c 0 cset "name='VA_AIF1_CAP Mixer DEC0'" 0 >/dev/null
amixer -c 0 cset "name='MultiMedia3 Mixer VA_CODEC_DMA_TX_0'" 0 >/dev/null
python3 - <<'PY'
import wave, struct, math
w=wave.open('/tmp/pw.wav'); n=w.getnframes(); d=w.readframes(n); n=len(d)//2
v=struct.unpack('<%dh'%n, d[:2*n])
for i in range(0,n,24000):
    s=v[i:i+24000]; m=sum(s)/len(s); ac=[x-m for x in s]
    print('blk %d: mean=%.1f rms=%.1f peak=%d' % (i//24000, m, math.sqrt(sum(x*x for x in ac)/len(ac)), max(max(ac),-min(ac))))
PY
