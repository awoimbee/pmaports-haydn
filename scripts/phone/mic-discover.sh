#!/bin/sh
# Try each VA DMIC input and measure the recorded level.
amixer -c 0 cset "name='MultiMedia3 Mixer VA_CODEC_DMA_TX_0'" 1 >/dev/null
amixer -c 0 cset "name='VA DEC0 MUX'" VA_DMIC >/dev/null
amixer -c 0 cset "name='VA_AIF1_CAP Mixer DEC0'" 1 >/dev/null

for d in 0 1 2 3 4 5; do
  amixer -c 0 cset "name='VA DMIC MUX0'" "DMIC$d" >/dev/null 2>&1
  sleep 0.3
  if ! arecord -D hw:0,2 -f S16_LE -c 1 -r 48000 -d 2 /tmp/mic$d.wav 2>/tmp/arec$d.log; then
    echo "DMIC$d: arecord failed: $(tail -1 /tmp/arec$d.log)"
    continue
  fi
  python3 - "$d" <<'PY'
import sys, wave, struct
d = sys.argv[1]
w = wave.open('/tmp/mic%s.wav' % d)
n = w.getnframes()
data = w.readframes(n)
n = len(data) // 2
if n == 0:
    print('DMIC%s: no frames' % d)
else:
    vals = struct.unpack('<%dh' % n, data[:2*n])
    peak = max(max(vals), -min(vals))
    rms = int((sum(v*v for v in vals) / n) ** 0.5)
    print('DMIC%s: frames=%d peak=%d rms=%d' % (d, n, peak, rms))
PY
done
amixer -c 0 cset "name='VA_AIF1_CAP Mixer DEC0'" 0 >/dev/null
amixer -c 0 cset "name='MultiMedia3 Mixer VA_CODEC_DMA_TX_0'" 0 >/dev/null
