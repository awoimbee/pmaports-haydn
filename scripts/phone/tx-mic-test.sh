#!/bin/sh
echo '=== TX path capture test'
amixer -c 0 cset "name='MultiMedia1 Mixer TX_CODEC_DMA_TX_3'" 1 >/dev/null
amixer -c 0 cset "name='TX DEC0 MUX'" MSM_DMIC >/dev/null
amixer -c 0 cset "name='TX_AIF1 CAP Mixer DEC0'" 1 >/dev/null
for d in 0 1 2 3 4 5 6 7; do
  amixer -c 0 cset "name='TX DMIC MUX0'" "DMIC$d" >/dev/null 2>&1
  sleep 0.3
  if ! arecord -D hw:0,0 -f S16_LE -c 1 -r 48000 -d 2 /tmp/tx$d.wav 2>/tmp/txerr$d; then
    echo "DMIC$d: arecord failed: $(tail -1 /tmp/txerr$d)"
    continue
  fi
  python3 - "$d" <<'PY'
import sys, wave, struct
d=sys.argv[1]; w=wave.open('/tmp/tx%s.wav'%d); n=w.getnframes(); x=w.readframes(n); n=len(x)//2
v=struct.unpack('<%dh'%n,x[:2*n])
print('DMIC%s: peak=%d rms=%d blocks=%s' % (d, max(max(v),-min(v)), int((sum(a*a for a in v)/n)**0.5), [max(max(v[i:i+24000]),-min(v[i:i+24000])) for i in range(0,n,24000)]))
PY
done
amixer -c 0 cset "name='TX_AIF1 CAP Mixer DEC0'" 0 >/dev/null
amixer -c 0 cset "name='MultiMedia1 Mixer TX_CODEC_DMA_TX_3'" 0 >/dev/null
echo '=== dmesg tail'
dmesg | tail -6
