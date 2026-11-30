#!/bin/sh
D=/sys/kernel/debug/regmap/0-03/registers
EV=$(grep -A5 'pm8350b-haptics' /proc/bus/input/devices | sed -n 's/.*event\([0-9]*\).*/\1/p' | head -1)
echo "event=$EV"
python3 - "$EV" <<'PY' &
import fcntl, struct, os, sys, time
dev = "/dev/input/event" + sys.argv[1]
EVIOCSFF = 0x40304580
FF_RUMBLE = 0x50
fd = os.open(dev, os.O_RDWR)
buf = bytearray(48)
struct.pack_into('<HhH', buf, 0, FF_RUMBLE, -1, 0)
struct.pack_into('<HH', buf, 10, 5000, 0)
struct.pack_into('<HH', buf, 14, 0xffff, 0xffff)
fcntl.ioctl(fd, EVIOCSFF, buf)
eid = struct.unpack_from('<h', buf, 2)[0]
print('eid', eid, flush=True)
os.write(fd, struct.pack('<qqHHi', 0, 0, 21, eid, 1))
time.sleep(6)
PY
P=$!
for t in 1 2 3 4 5; do
  sleep 1
  echo "--- t=${t}s: $(grep -E '^f046:|^f04c:|^f126:' $D | tr '\n' ' ')"
done
wait $P
echo '=== dmesg'
dmesg | grep -iE 'haptic' | tail -8
