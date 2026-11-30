#!/bin/sh
# Play a loud 1 kHz tone on the speakers while recording a DMIC, so the
# recording proves both directions.
python3 - <<'PY'
import struct, math, wave
sr = 48000
n = sr * 4
frames = bytearray()
for i in range(n):
    v = int(12000 * math.sin(2*math.pi*1000*i/sr))
    frames += struct.pack('<hh', v, v)
w = wave.open('/tmp/tone.wav', 'wb')
w.setnchannels(2); w.setsampwidth(2); w.setframerate(sr)
w.writeframes(bytes(frames)); w.close()
print('tone written')
PY

amixer -c 0 cset "name='MultiMedia3 Mixer VA_CODEC_DMA_TX_0'" 1 >/dev/null
amixer -c 0 cset "name='VA DEC0 MUX'" VA_DMIC >/dev/null
amixer -c 0 cset "name='VA_AIF1_CAP Mixer DEC0'" 1 >/dev/null
amixer -c 0 cset "name='VA DMIC MUX0'" DMIC2 >/dev/null

amixer -c 0 cset "name='PRI_MI2S_RX Audio Mixer MultiMedia1'" 1 >/dev/null
# amp volumes to max where available
for nid in 96 97; do amixer -c 0 cset numid=$nid 100% >/dev/null 2>&1; done

echo '=== quiet reference (2 s)'
arecord -D hw:0,2 -f S16_LE -c 1 -r 48000 -d 2 /tmp/quiet.wav 2>/dev/null

echo '=== tone playing + recording (4 s)'
aplay -D hw:0,0 -q /tmp/tone.wav &
AP=$!
arecord -D hw:0,2 -f S16_LE -c 1 -r 48000 -d 4 /tmp/during.wav 2>/dev/null
wait $AP 2>/dev/null

amixer -c 0 cset "name='PRI_MI2S_RX Audio Mixer MultiMedia1'" 0 >/dev/null
amixer -c 0 cset "name='VA_AIF1_CAP Mixer DEC0'" 0 >/dev/null
amixer -c 0 cset "name='MultiMedia3 Mixer VA_CODEC_DMA_TX_0'" 0 >/dev/null

python3 - <<'PY'
import wave, struct
for name in ('quiet', 'during'):
    w = wave.open('/tmp/%s.wav' % name)
    n = w.getnframes()
    data = w.readframes(n)
    n = len(data)//2
    vals = struct.unpack('<%dh' % n, data[:2*n])
    # per-0.25 s blocks
    blk = 12000
    peaks = [max(max(vals[i:i+blk]), -min(vals[i:i+blk])) for i in range(0, n, blk)]
    rms = int((sum(v*v for v in vals)/n) ** 0.5)
    print('%s: peak=%d rms=%d blocks=%s' % (name, max(peaks), rms, peaks[:12]))
PY
