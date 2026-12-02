#!/bin/sh
# Install the r2 UCM (headphones on their own front end), check that PulseAudio
# keeps the speaker, and put the user's session back on the speaker sink.  If
# the speaker sink does not come up, roll back to r1 (the known-good layout).
id=$(id -u user)
P="runuser -u user -- env XDG_RUNTIME_DIR=/run/user/$id"
G="runuser -u greetd -- env XDG_RUNTIME_DIR=/run/user/$(id -u greetd)"

restart_pa() {
	$P pulseaudio -k 2>/dev/null
	sleep 2
	$P pulseaudio --start --log-target=syslog 2>/dev/null
	sleep 6
}

summary() {
	echo "-- profiles"; $P pactl list cards 2>/dev/null | grep -E 'Active Profile|^\t\tHiFi' | sed 's/(sinks.*available/... available/'
	echo "-- sinks";    $P pactl list short sinks 2>/dev/null
	echo "-- sources";  $P pactl list short sources 2>/dev/null | grep -v monitor
	echo "-- default";  echo "sink=$($P pactl get-default-sink 2>/dev/null) source=$($P pactl get-default-source 2>/dev/null)"
}

echo "== before"; apk info -v 2>/dev/null | grep alsa-ucm-conf-xiaomi; summary

apk add --allow-untrusted --no-network /tmp/ucm-r2.apk 2>&1 | tail -1
apk info -v 2>/dev/null | grep alsa-ucm-conf-xiaomi
alsaucm -c hw:0 list _devices/HiFi 2>&1 | head -6

# Forget the stored card profile and default sink/source so the old
# "HiFi (Headphones, Mic)" selection does not stick.  App volumes are kept.
for d in /home/user/.local/state/pulse /home/user/.config/pulse; do
	[ -d $d ] && rm -f $d/*card-database* $d/*default-sink $d/*default-source 2>/dev/null
done
restart_pa

if $P pactl list short sinks 2>/dev/null | grep -q 'HiFi__Speaker__sink'; then
	S=$($P pactl list short sinks | awk '/HiFi__Speaker__sink/{print $2; exit}')
	$P pactl set-default-sink "$S"
	M=$($P pactl list short sources | awk '/HiFi__Mic__source/{print $2; exit}')
	[ -n "$M" ] && $P pactl set-default-source "$M"
	echo "== r2 OK"
else
	echo "== r2: no speaker sink, rolling back to r1"
	apk add --allow-untrusted --no-network /tmp/ucm-r1.apk 2>&1 | tail -1
	restart_pa
	S=$($P pactl list short sinks | awk '/HiFi__Speaker__sink/{print $2; exit}')
	[ -n "$S" ] && $P pactl set-card-profile alsa_card.platform-sound 'HiFi (Mic, Speaker)' 2>/dev/null
	[ -n "$S" ] && $P pactl set-default-sink "$S"
fi
echo "== after"; summary

echo "== playback through the default sink"
python3 - <<'PY'
import struct, math, wave
sr=48000; fr=bytearray()
for i in range(int(sr*1.5)):
    v=int(16000*math.sin(2*math.pi*660*i/sr)); fr+=struct.pack('<hh',v,v)
w=wave.open('/tmp/beep.wav','wb'); w.setnchannels(2); w.setsampwidth(2); w.setframerate(sr); w.writeframes(bytes(fr)); w.close()
PY
chmod 644 /tmp/beep.wav
$P paplay /tmp/beep.wav; echo "paplay exit $?"
for a in 1-0040 1-0041; do
	printf '%s PWR_CTRL1 ' $a; grep '^00002014:' /sys/kernel/debug/regmap/$a/registers 2>/dev/null | cut -d' ' -f2
done
