#!/bin/sh
echo '=== uptime'; uptime
echo '=== tx controls present'
amixer -c 0 controls 2>/dev/null | grep -E "TX_AIF1_CAP|TX DMIC MUX0|TX DEC0 MUX"
echo
echo '=== dmesg audio'
dmesg | grep -iE 'asoc|tx_macro|tx-macro|no backend|wcd938' | tail -10
echo
echo '=== capture test via TX macro'
amixer -c 0 cset "name='MultiMedia1 Mixer TX_CODEC_DMA_TX_3'" 1 2>&1 | tail -1
amixer -c 0 cset "name='TX DEC0 MUX'" MSM_DMIC 2>&1 | tail -1
amixer -c 0 cset "name='TX_AIF1 CAP Mixer DEC0'" 1 2>&1 | tail -1
for d in 0 2; do
  amixer -c 0 cset "name='TX DMIC MUX0'" "DMIC$d" 2>&1 | tail -1
  arecord -D hw:0,0 -f S16_LE -c 1 -r 48000 -d 2 /tmp/td$d.wav 2>/tmp/tde$d
  echo "DMIC$d arecord exit=$? $(tail -1 /tmp/tde$d)"
  [ -s /tmp/td$d.wav ] && python3 - "$d" <<'PY'
import sys, wave, struct
d=sys.argv[1]; w=wave.open('/tmp/td%s.wav'%d); n=w.getnframes(); x=w.readframes(n); n=len(x)//2
v=struct.unpack('<%dh'%n,x[:2*n])
print('DMIC%s: peak=%d rms=%d blocks=%s' % (d, max(max(v),-min(v)), int((sum(a*a for a in v)/n)**0.5), [max(max(v[i:i+24000]),-min(v[i:i+24000])) for i in range(0,n,24000)]))
PY
done
amixer -c 0 cset "name='TX_AIF1 CAP Mixer DEC0'" 0 >/dev/null
amixer -c 0 cset "name='MultiMedia1 Mixer TX_CODEC_DMA_TX_3'" 0 >/dev/null
