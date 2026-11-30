#!/bin/sh
python3 - <<'PY'
import struct, math, wave
sr=48000; n=sr*3
fr=bytearray()
for i in range(n):
    v=int(30000*math.sin(2*math.pi*440*i/sr)); fr+=struct.pack('<hh',v,v)
w=wave.open('/tmp/tone3s.wav','wb'); w.setnchannels(2); w.setsampwidth(2); w.setframerate(sr); w.writeframes(bytes(fr)); w.close()
PY
amixer -c 0 cset "name='VA DEC0 MUX'" VA_DMIC >/dev/null 2>&1
amixer -c 0 cset "name='VA_AIF1_CAP Mixer DEC0'" 1 >/dev/null 2>&1
amixer -c 0 cset "name='MultiMedia3 Mixer VA_CODEC_DMA_TX_0'" 1 >/dev/null 2>&1
amixer -c 0 cset "name='RCV Analog PCM Volume'" 0 >/dev/null 2>&1
amixer -c 0 cset "name='SPK Analog PCM Volume'" 0 >/dev/null 2>&1
amixer -c 0 cset "name='TERT_MI2S_RX Audio Mixer MultiMedia1'" 1 >/dev/null 2>&1
for case in spk rcv; do
  if [ "$case" = spk ]; then
    amixer -c 0 cset "name='SPK Digital PCM Volume'" 913 >/dev/null 2>&1
    amixer -c 0 cset "name='RCV Digital PCM Volume'" 1 >/dev/null 2>&1
  else
    amixer -c 0 cset "name='SPK Digital PCM Volume'" 1 >/dev/null 2>&1
    amixer -c 0 cset "name='RCV Digital PCM Volume'" 913 >/dev/null 2>&1
  fi
  for i in 0 1 2 3 4 5; do
    amixer -c 0 cset "name='VA DMIC MUX0'" DMIC$i >/dev/null 2>&1
    arecord -D hw:0,2 -f S16_LE -r 48000 -c 1 -d 4 /tmp/cap_${case}_dmic$i.wav >/dev/null 2>&1 &
    sleep 0.6
    aplay -D hw:0,0 -q /tmp/tone3s.wav >/dev/null 2>&1
    wait
    echo "done $case dmic$i"
  done
done
amixer -c 0 cset "name='TERT_MI2S_RX Audio Mixer MultiMedia1'" 0 >/dev/null 2>&1
amixer -c 0 cset "name='VA_AIF1_CAP Mixer DEC0'" 0 >/dev/null 2>&1
amixer -c 0 cset "name='MultiMedia3 Mixer VA_CODEC_DMA_TX_0'" 0 >/dev/null 2>&1
amixer -c 0 cset "name='SPK Digital PCM Volume'" 817 >/dev/null 2>&1
amixer -c 0 cset "name='RCV Digital PCM Volume'" 817 >/dev/null 2>&1
