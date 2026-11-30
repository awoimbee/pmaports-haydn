#!/bin/sh
echo '=== card'; cat /proc/asound/cards
echo
echo '=== tx capture via TX_CODEC_DMA_TX_0'
amixer -c 0 cset "name='MultiMedia1 Mixer TX_CODEC_DMA_TX_0'" 1 2>&1 | tail -1
amixer -c 0 cset "name='TX DEC0 MUX'" MSM_DMIC 2>&1 | tail -1
amixer -c 0 cset "name='TX_AIF1 CAP Mixer DEC0'" 1 2>&1 | tail -1
for d in 0 2; do
  amixer -c 0 cset "name='TX DMIC MUX0'" "DMIC$d" >/dev/null 2>&1
  arecord -D hw:0,0 -f S16_LE -c 1 -r 48000 -d 2 /tmp/x$d.wav 2>/tmp/xe$d
  echo "DMIC$d exit=$? $(tail -1 /tmp/xe$d)"
  if [ -s /tmp/x$d.wav ]; then
    python3 - "$d" <<'PY'
import sys, wave, struct
d=sys.argv[1]; w=wave.open('/tmp/x%s.wav'%d); n=w.getnframes(); x=w.readframes(n); n=len(x)//2
v=struct.unpack('<%dh'%n,x[:2*n])
print('DMIC%s peak=%d rms=%d blocks=%s' % (d, max(max(v),-min(v)), int((sum(a*a for a in v)/n)**0.5), [max(max(v[i:i+24000]),-min(v[i:i+24000])) for i in range(0,n,24000)]))
PY
  fi
done
amixer -c 0 cset "name='TX_AIF1 CAP Mixer DEC0'" 0 >/dev/null 2>&1
amixer -c 0 cset "name='MultiMedia1 Mixer TX_CODEC_DMA_TX_0'" 0 >/dev/null 2>&1
echo '=== dmesg'
dmesg | grep -iE 'afe|q6afe|asoc|tx' | tail -10
