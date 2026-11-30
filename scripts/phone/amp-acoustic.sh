#!/bin/sh
python3 - <<'PY'
import struct, math, wave
sr=48000; n=sr*3
fr=bytearray()
for i in range(n):
    v=int(30000*math.sin(2*math.pi*3000*i/sr)); fr+=struct.pack('<hh',v,v)
w=wave.open('/tmp/tone3k.wav','wb'); w.setnchannels(2); w.setsampwidth(2); w.setframerate(sr); w.writeframes(bytes(fr)); w.close()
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
  arecord -D hw:0,2 -f S16_LE -r 48000 -c 1 -d 3 /tmp/cap_$c.wav >/dev/null 2>&1 &
  sleep 0.3
  aplay -D hw:0,0 -q /tmp/tone3k.wav >/dev/null 2>&1
  wait
  echo "done $c"
done
spk_off
mic_off
vol 817 817
python3 - <<'PY'
import wave, struct, math
def goertzel(samples, sr, freq):
    n = len(samples)
    w = 2*math.pi*freq/sr
    c = 2*math.cos(w)
    s0 = s1 = s2 = 0.0
    for x in samples:
        s0 = x + c*s1 - s2
        s2, s1 = s1, s0
    p = s1*s1 + s2*s2 - c*s1*s2
    return math.sqrt(max(p,0))/ (n/2)
for c in ['both','spk_muted','rcv_muted','both_muted']:
    try:
        w = wave.open('/tmp/cap_%s.wav' % c); n=w.getnframes(); d=w.readframes(n); w.close()
        s = struct.unpack('<%dh' % (len(d)//2), d[:len(d)//2*2])
        rms = math.sqrt(sum(x*x for x in s)/len(s)) if s else 0
        mag = goertzel(s, 48000, 3000)
        print('%-10s rms=%7.1f  mag3k=%8.1f' % (c, rms, mag))
    except Exception as e:
        print(c, 'error', e)
PY
