#!/bin/sh
D=/sys/kernel/debug/regmap/0-03/registers
EV=$(grep -A5 'pm8350b-haptics' /proc/bus/input/devices | sed -n 's/.*event\([0-9]*\).*/\1/p' | head -1)
echo "event=${EV:-4}"
python3 - "${EV:-4}" <<'PY' &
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
print('uploaded FF_RUMBLE effect', eid, flush=True)
os.write(fd, struct.pack('<qqHHi', 0, 0, 21, eid, 1))
time.sleep(2.6)
print('done', flush=True)
PY
P=$!
sleep 0.5
echo '=== while playing'
grep -E '^f046:|^f048:|^f04c:|^f063:|^f026:' $D
sleep 1.6
echo '=== after replay length'
grep -E '^f046:|^f048:|^f04c:|^f063:' $D
wait $P
echo '=== stable registers (should be boost off after 2 s)'
sleep 2.5
grep -E '^f046:|^f048:|^f04c:' $D
