#!/bin/sh
amixer -c 0 cset "name='MultiMedia3 Mixer VA_CODEC_DMA_TX_0'" 1 >/dev/null 2>&1
amixer -c 0 cset "name='VA DEC0 MUX'" VA_DMIC >/dev/null 2>&1
amixer -c 0 cset "name='VA DMIC MUX0'" DMIC0 >/dev/null 2>&1
amixer -c 0 cset "name='VA_AIF1_CAP Mixer DEC0'" 1 >/dev/null 2>&1
dmesg -C
arecord -D hw:0,2 -f S16_LE -r 48000 -c 1 -d 10 /tmp/mic.wav 2>&1 | tail -2
amixer -c 0 cset "name='VA_AIF1_CAP Mixer DEC0'" 0 >/dev/null 2>&1
amixer -c 0 cset "name='MultiMedia3 Mixer VA_CODEC_DMA_TX_0'" 0 >/dev/null 2>&1
python3 - <<'PY'
import wave, struct, math
try:
    w = wave.open('/tmp/mic.wav'); n=w.getnframes(); d=w.readframes(n); w.close()
    s = struct.unpack('<%dh' % (len(d)//2), d[:len(d)//2*2])
    peak = max(abs(x) for x in s) if s else 0
    rms = int(math.sqrt(sum(x*x for x in s)/len(s))) if s else 0
    print('captured frames', n, 'peak', peak, 'rms', rms)
except Exception as e:
    print('no recording:', e)
PY
dmesg | grep -iE 'va-macro|lpass|soundwire|wcd|asoc|q6asm|error|fail' | tail -10
