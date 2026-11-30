#!/bin/sh
python3 - <<'PY'
import struct, math, wave
sr=48000; n=sr*3
fr=bytearray()
for i in range(n):
    v=int(30000*math.sin(2*math.pi*440*i/sr)); fr+=struct.pack('<hh',v,v)
w=wave.open('/tmp/tone440b.wav','wb'); w.setnchannels(2); w.setsampwidth(2); w.setframerate(sr); w.writeframes(bytes(fr)); w.close()
PY
mic_on() {
  amixer -c 0 cset "name='MultiMedia3 Mixer VA_CODEC_DMA_TX_0'" 1 >/dev/null 2>&1
  amixer -c 0 cset "name='VA DEC0 MUX'" VA_DMIC >/dev/null 2>&1
  amixer -c 0 cset "name='VA DMIC MUX0'" DMIC0 >/dev/null 2>&1
  amixer -c 0 cset "name='VA_AIF1_CAP Mixer DEC0'" 1 >/dev/null 2>&1
}
mic_off() {
  amixer -c 0 cset "name='VA_AIF1_CAP Mixer DEC0'" 0 >/dev/null 2>&1
  amixer -c 0 cset "name='MultiMedia3 Mixer VA_CODEC_DMA_TX_0'" 0 >/dev/null 2>&1
}
spk_on() { amixer -c 0 cset "name='TERT_MI2S_RX Audio Mixer MultiMedia1'" 1 >/dev/null 2>&1; }
spk_off() { amixer -c 0 cset "name='TERT_MI2S_RX Audio Mixer MultiMedia1'" 0 >/dev/null 2>&1; }
vol() { amixer -c 0 cset "name='SPK Digital PCM Volume'" $1 >/dev/null 2>&1; amixer -c 0 cset "name='RCV Digital PCM Volume'" $2 >/dev/null 2>&1; }
mic_on
spk_on
for c in both spk_muted rcv_muted both_muted; do
  case $c in
    both) vol 817 817 ;;
    spk_muted) vol 1 817 ;;
    rcv_muted) vol 817 1 ;;
    both_muted) vol 1 1 ;;
  esac
  arecord -D hw:0,2 -f S16_LE -r 48000 -c 1 -d 4 /tmp/cap_$c.wav >/dev/null 2>&1 &
  sleep 0.5
  aplay -D hw:0,0 -q /tmp/tone440b.wav >/dev/null 2>&1
  wait
  echo "done $c"
done
spk_off
mic_off
vol 817 817
