#!/bin/sh
D=/sys/kernel/debug/regmap/0-03/registers
python3 - <<'PY' &
import fcntl, struct, os, time
EVIOCSFF = 0x40304580
FF_RUMBLE = 0x52
fd = os.open('/dev/input/event4', os.O_RDWR)
buf = bytearray(48)
struct.pack_into('<HhH', buf, 0, FF_RUMBLE, -1, 0)
struct.pack_into('<HH', buf, 6, 0, 0)
struct.pack_into('<HH', buf, 10, 1500, 0)
struct.pack_into('<HH', buf, 14, 0xffff, 0xffff)
fcntl.ioctl(fd, EVIOCSFF, buf)
eid = struct.unpack_from('<h', buf, 2)[0]
print('uploaded effect id', eid)
os.write(fd, struct.pack('<qqHHi', 0, 0, 21, eid, 1))
time.sleep(1.2)
os.write(fd, struct.pack('<qqHHi', 0, 0, 21, eid, 0))
time.sleep(0.2)
fcntl.ioctl(fd, 0x40044581, eid)
print('played')
PY
P=$!
sleep 0.4
echo '=== registers while playing'
grep -E '^f04[6-9a-c]:|^f063:|^f066:' $D 2>/dev/null
sleep 0.5
echo '=== again'
grep -E '^f04[6-9a-c]:|^f063:|^f066:' $D 2>/dev/null
wait $P
echo '=== after stop'
grep -E '^f04[6-9a-c]:|^f063:|^f066:' $D 2>/dev/null
echo '=== dmesg'
dmesg | tail -6
