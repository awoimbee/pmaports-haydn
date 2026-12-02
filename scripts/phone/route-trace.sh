#!/bin/sh
r() {
	for c in "TERT_MI2S_RX Audio Mixer MultiMedia1" "MultiMedia3 Mixer VA_CODEC_DMA_TX_0" "RX_CODEC_DMA_RX_0 Audio Mixer MultiMedia1"; do
		printf '  %-42s %s\n' "$c" "$(amixer -c 0 cget "name='$c'" | sed -n 's/.*: values=//p')"
	done
}
echo "== before"; r
echo "== alsaucm set verb, list"; alsaucm -c hw:0 set _verb HiFi; r
echo "== open capture through the _ucm prefix twice (as PulseAudio does)"
for i in 1 2; do
	arecord -D "_ucm0001.hw:X11i,2" -f S16_LE -r 48000 -c 1 -s 480 /tmp/r.wav >/dev/null 2>&1 && echo "  open $i ok" || echo "  open $i FAIL"
	r
done
echo "== after probe"; sh /tmp/pp.sh >/dev/null 2>&1; r
echo "== ucm pcm config"; grep -rn "_ucm\|LibraryConfig" /usr/share/alsa/ucm2/ucm.conf /usr/share/alsa/ucm2/lib/*.conf 2>/dev/null | head -5
