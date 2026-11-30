#!/bin/sh
# Play a short FF_RUMBLE on the PM8350B haptics and dump the key registers.
# NOTE: in the current input uapi FF_RUMBLE is 0x50 (0x52 is FF_CONSTANT).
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
struct.pack_into('<HH', buf, 10, 1200, 0)      # replay.length = 1200 ms
struct.pack_into('<HH', buf, 14, 0xffff, 0xffff)  # strong, weak
fcntl.ioctl(fd, EVIOCSFF, buf)
eid = struct.unpack_from('<h', buf, 2)[0]
print('uploaded FF_RUMBLE effect', eid, flush=True)
os.write(fd, struct.pack('<qqHHi', 0, 0, 21, eid, 1))
time.sleep(2.5)
print('done', flush=True)
PY
P=$!
sleep 0.5
echo '=== while playing'
grep -E '^f046:|^f048:|^f04c:|^f063:' $D
sleep 1.5
echo '=== after replay length'
grep -E '^f046:|^f048:|^f04c:|^f063:' $D
wait $P
