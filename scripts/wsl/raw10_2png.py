#!/usr/bin/env python3
# Unpack MIPI RAW10 from the CAMSS RDI, demosaic half-res, gray-world AWB.
# usage: raw10_2png2.py in.raw out.png W H STRIDE PATTERN
import sys, struct, zlib

inp, outp, W, H, STRIDE = sys.argv[1], sys.argv[2], int(sys.argv[3]), int(sys.argv[4]), int(sys.argv[5])
pattern = sys.argv[6] if len(sys.argv) > 6 else 'RGGB'
data = open(inp, 'rb').read()
groups = (W + 3) // 4
need_line = groups * 5
assert STRIDE >= need_line and len(data) >= STRIDE * H

vals = [[0] * W for _ in range(H)]
for y in range(H):
    off = y * STRIDE
    line = data[off:off + need_line]
    row = vals[y]
    for g in range(groups):
        b0, b1, b2, b3, b4 = line[g*5:g*5+5]
        x = g * 4
        row[x] = (b0 << 2) | ((b4 >> 0) & 3)
        if x+1 < W: row[x+1] = (b1 << 2) | ((b4 >> 2) & 3)
        if x+2 < W: row[x+2] = (b2 << 2) | ((b4 >> 4) & 3)
        if x+3 < W: row[x+3] = (b3 << 2) | ((b4 >> 6) & 3)

ow, oh = W // 2, H // 2
# gather raw channel planes
R = [[0]*ow for _ in range(oh)]
G = [[0]*ow for _ in range(oh)]
B = [[0]*ow for _ in range(oh)]
for oy in range(oh):
    y = oy * 2
    r0, r1 = vals[y], vals[y+1]
    for ox in range(ow):
        x = ox * 2
        c00, c01, c10, c11 = r0[x], r0[x+1], r1[x], r1[x+1]
        if pattern == 'RGGB':
            r, g, b = c00, (c01+c10)//2, c11
        elif pattern == 'BGGR':
            b, g, r = c00, (c01+c10)//2, c11
        elif pattern == 'GRBG':
            g, r, b = c00, c01, c10
            g = (c00 + c11)//2
        else:  # GBRG
            g, b, r = c00, c01, c10
            g = (c00 + c11)//2
        R[oy][ox] = r; G[oy][ox] = g; B[oy][ox] = b

# black level per channel from the darkest 1%
def stats(plane):
    flat = sorted(plane[oy][ox] for oy in range(0, oh, 8) for ox in range(0, ow, 8))
    return flat[int(len(flat)*0.01)], flat[int(len(flat)*0.995)]
br, wr = stats(R); bg, wg = stats(G); bb, wb = stats(B)
# gray world: match channel means after black subtraction
def mean(plane, bl):
    vals_ = [plane[oy][ox]-bl for oy in range(0, oh, 4) for ox in range(0, ow, 4)]
    return sum(vals_)/len(vals_) if vals_ else 1
mr, mg, mb = max(mean(R,br),1), max(mean(G,bg),1), max(mean(B,bb),1)
target = (mr+mg+mb)/3
kr, kg, kb = target/mr, target/mg, target/mb

def scale(v, bl, wl, k):
    v = (v - bl) * k
    v = v * 255 // max(1, (wl - bl))
    return 0 if v < 0 else (255 if v > 255 else int(v))

rows = []
for oy in range(oh):
    row = bytearray([0])
    for ox in range(ow):
        row += bytes((scale(R[oy][ox], br, wr, kr),
                      scale(G[oy][ox], bg, wg, kg),
                      scale(B[oy][ox], bb, wb, kb)))
    rows.append(bytes(row))

def chunk(tag, payload):
    return struct.pack('>I', len(payload)) + tag + payload + struct.pack('>I', zlib.crc32(tag + payload) & 0xffffffff)
png = b'\x89PNG\r\n\x1a\n'
png += chunk(b'IHDR', struct.pack('>IIBBBBB', ow, oh, 8, 2, 0, 0, 0))
png += chunk(b'IDAT', zlib.compress(b''.join(rows), 6))
png += chunk(b'IEND', b'')
open(outp, 'wb').write(png)
print('wrote', outp, ow, 'x', oh, pattern, 'gains', round(kr,2), round(kg,2), round(kb,2))
