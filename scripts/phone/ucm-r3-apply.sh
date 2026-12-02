#!/bin/sh
# Install the speaker+mic-only UCM (r3), drop the stored "Headphones" card
# profile, and check the user's PulseAudio comes back on the speaker.
id=$(id -u user)
P="runuser -u user -- env XDG_RUNTIME_DIR=/run/user/$id"
G="runuser -u greetd -- env XDG_RUNTIME_DIR=/run/user/$(id -u greetd)"

echo "== up $(cut -d' ' -f1 /proc/uptime)s, PA: $(pgrep -a -x pulseaudio | awk '{print $1}' | tr '\n' ' ')"
apk add --allow-untrusted --no-network /tmp/ucm-r3.apk 2>&1 | tail -1
apk info -v 2>/dev/null | grep alsa-ucm-conf-xiaomi
alsaucm -c hw:0 list _devices/HiFi 2>&1 | grep -E '^ +[0-9]+:'

for d in /home/user/.local/state/pulse /home/user/.config/pulse; do
	[ -d $d ] && { ls $d | grep -E 'card-database|default-(sink|source)'; rm -f $d/*card-database* $d/*default-sink $d/*default-source; }
done

$P pulseaudio -k 2>/dev/null; $G pulseaudio -k 2>/dev/null
sleep 2
$G pulseaudio --start --log-target=syslog 2>/dev/null
$P pulseaudio --start --log-target=syslog 2>/dev/null
sleep 6

for who in user greetd; do
	eval "X=\$$( [ $who = user ] && echo P || echo G )"
	echo "== $who"
	$X pactl list cards 2>/dev/null | grep -E 'Active Profile|^\t\tHiFi' | sed 's/ (sinks.*available/ ... available/'
	$X pactl list short sinks 2>/dev/null
	$X pactl list short sources 2>/dev/null | grep -v monitor
done

S=$($P pactl list short sinks | awk '/HiFi__Speaker__sink/{print $2; exit}')
[ -n "$S" ] && $P pactl set-default-sink "$S"
echo "default sink: $($P pactl get-default-sink)"

python3 - <<'PY'
import struct, math, wave
sr=48000; fr=bytearray()
for i in range(int(sr*1.5)):
    v=int(16000*math.sin(2*math.pi*660*i/sr)); fr+=struct.pack('<hh',v,v)
w=wave.open('/tmp/beep.wav','wb'); w.setnchannels(2); w.setsampwidth(2); w.setframerate(sr); w.writeframes(bytes(fr)); w.close()
PY
chmod 644 /tmp/beep.wav
$P paplay /tmp/beep.wav; echo "paplay exit $?"
echo "== journal"; journalctl -b --no-pager -o cat 2>/dev/null | grep -E 'working profile|Error opening PCM' | tail -3
