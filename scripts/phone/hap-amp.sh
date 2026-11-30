#!/bin/sh
D=/sys/kernel/debug/regmap/0-03/registers
EV=$(grep -A5 'pm8350b-haptics' /proc/bus/input/devices | sed -n 's/.*event\([0-9]*\).*/\1/p' | head -1)
echo "event=$EV"
python3 - "$EV" <<'PY'
import fcntl, struct, os, sys, time
dev = "/dev/input/event" + sys.argv[1]
EVIOCSFF = 0x40304580
FF_RUMBLE = 0x50
fd = os.open(dev, os.O_RDWR)
buf = bytearray(48)
struct.pack_into('<HhH', buf, 0, FF_RUMBLE, -1, 0)
struct.pack_into('<HH', buf, 10, 1500, 0)
struct.pack_into('<HH', buf, 14, 0xffff, 0xffff)
fcntl.ioctl(fd, EVIOCSFF, buf)
eid = struct.unpack_from('<h', buf, 2)[0]
os.write(fd, struct.pack('<qqHHi', 0, 0, 21, eid, 1))
time.sleep(1.0)
PY
P=$!
sleep 0.5
echo '=== while playing'
grep -E '^f126:|^f046:|^f048:|^f04c:|^f063:' $D
wait $P
echo '=== dmesg (warnings?)'
dmesg | grep -iE 'haptic|RCU read-side|context switch' | tail -8
