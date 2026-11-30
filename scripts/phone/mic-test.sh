#!/bin/sh
echo '=== capture devices'
arecord -l 2>&1 | head -12
echo '=== VA capture controls'
amixer -c 0 controls 2>/dev/null | grep -iE 'VA_CODEC_DMA_TX_0|VA.*Mixer' | head -8
echo '=== enable route'
amixer -c 0 cset "name='MultiMedia1 Mixer VA_CODEC_DMA_TX_0'" 1 2>&1 | tail -1
[dmesg 2>/dev/null] >/dev/null
dmesg -C
echo '=== record 4 s (make some noise!)'
arecord -D hw:0,0 -f S16_LE -r 48000 -c 2 -d 4 /tmp/mic.wav 2>&1 | tail -3
amixer -c 0 cset "name='MultiMedia1 Mixer VA_CODEC_DMA_TX_0'" 0 >/dev/null 2>&1
echo '=== analysis'
python3 - <<'PY'
import wave, struct, math
try:
    w = wave.open('/tmp/mic.wav')
    n = w.getnframes(); d = w.readframes(n)
    w.close()
    s = struct.unpack('<%dh' % (len(d)//2), d[:len(d)//2*2])
    peak = max(abs(x) for x in s) if s else 0
    rms = int(math.sqrt(sum(x*x for x in s)/len(s))) if s else 0
    print('frames', n, 'peak', peak, 'rms', rms)
except Exception as e:
    print('no recording:', e)
PY
echo '=== dmesg'
dmesg | grep -iE 'va-macro|lpass|soundwire|wcd|asoc|q6asm|error' | tail -12
