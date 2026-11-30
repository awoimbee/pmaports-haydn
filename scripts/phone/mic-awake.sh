#!/bin/sh
echo '=== force codec + va macro awake'
echo on > /sys/bus/platform/devices/audio-codec/power/control
echo on > /sys/bus/platform/devices/3370000.codec/power/control
sleep 0.3
echo "codec: $(cat /sys/bus/platform/devices/audio-codec/power/runtime_status) va: $(cat /sys/bus/platform/devices/3370000.codec/power/runtime_status)"

amixer -c 0 cset "name='MultiMedia3 Mixer VA_CODEC_DMA_TX_0'" 1 >/dev/null
amixer -c 0 cset "name='VA DEC0 MUX'" VA_DMIC >/dev/null
amixer -c 0 cset "name='VA_AIF1_CAP Mixer DEC0'" 1 >/dev/null
amixer -c 0 cset "name='VA DMIC MUX0'" DMIC2 >/dev/null
arecord -D hw:0,2 -f S16_LE -c 1 -r 48000 -d 6 /tmp/awake.wav 2>/dev/null
amixer -c 0 cset "name='VA_AIF1_CAP Mixer DEC0'" 0 >/dev/null
amixer -c 0 cset "name='MultiMedia3 Mixer VA_CODEC_DMA_TX_0'" 0 >/dev/null
python3 - <<'PY'
import wave, struct
w=wave.open('/tmp/awake.wav'); n=w.getnframes(); d=w.readframes(n); n=len(d)//2
v=struct.unpack('<%dh'%n, d[:2*n])
print('blocks:', [max(max(v[i:i+24000]),-min(v[i:i+24000])) for i in range(0,n,24000)])
PY
