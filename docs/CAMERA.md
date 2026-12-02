# Camera — ultra-wide (IMX355) captures RAW frames

Status (2026-12-02): **the ultra-wide camera works on mainline.** One raw
Bayer frame can be captured from `/dev/video0` at 3280x2464; the paper
text in the frame is legible.

This is the **raw RDI path only** (no ISP, no 3A).  The other three
modules still need sensor drivers (see the bottom).

## Hardware found on `haydnpro` (Mi 11i)

| module | sensor | CCI | CSIPHY | MCLK / reset | rails |
|---|---|---|---|---|---|
| ultra-wide | Sony IMX355 | CCI1 master 1 (`i2c-6`, 0x1a) | 1 | MCLK3 (gpio103) / gpio117 | avdd `pm8008i_l4`, dvdd `pm8350c_l10`, dovdd `pm8008i_l6` |

The PM8008i camera PMIC sits on `&i2c13` at 0x8/0x9.  Its enable pin
**gpio33 must be driven high** before the chip answers at 0x9; this is
done with a pinctrl state on the PM8008 node.

## Kernel changes (pmaports patches 0016-0027)

- `0016`-`0019`: SM8350 CAMCC clock controller (Lucid 5LPE PLL, GDSCs).
- `0020`-`0022`: CCI controllers and camera MCLK pinctrl.
- `0023`: CAMSS platform data for SM8350 (6 CSIPHY v1.2.3, 5 CSID, 5 VFE;
  VFE 580 on the VFE-480 bus, CSID 580 on gen2).
- `0024`: PM8008 MFD allows a missing IRQ (the Mi 11i leaves it open).
- `0025`: VFE format/alignment helpers know `CAMSS_8350`.
- `0026`: the exact SM8350 CSIPHY 1.2.3 vendor register sequence (the
  SM6350 table is not enough: 0x0824 = 0x72 is missing).
- `0027`: **CAMSS uses the SM8350 SMMU grouping**
  `iommus = <&apps_smmu 0x800 0x440>`.  With the SM8250-style eight
  per-SID entries the first VFE DMA wedges the interconnect and the phone
  resets; with the single SMR the same capture works.

Board DTS additions: PM8008i regulators, IMX355 on `&cci1_i2c1`, MCLK3
pinctrl, reset GPIO117, `csiphy1_in` endpoint.

### Two gotchas that cost the most time

1. **Lane numbers on the CSIPHY endpoint are 0-based.**  The sensor
   endpoint uses the usual `<1 2 3 4>`; the `&camss_portN` endpoint is
   parsed into `csiphy->cfg.csi2` and must use `<0 1 2 3>` (or `<0 1>`).
   Using `<1 2 3 4>` there selects the wrong physical lanes and nothing
   arrives.
2. **The V4L2 pixelformat must match the RDI mbus code.**  For
   `SRGGB10_1X10` use **`pRAA`** (not `pGAA`, not `GB10`), otherwise
   `STREAMON` fails with `EPIPE` in `video_check_format()`.

## Capturing

```sh
ssh user@172.16.42.1
sudo sh /path/to/capture-imx355.sh /tmp/frame.raw
# pull it to the host, then:
python3 scripts/wsl/raw10_2png.py frame.raw frame.png 3280 2464 4112 RGGB
```

The frame is **MIPI RAW10 packed**: 4 pixels in 5 bytes.  The VFE line
stride is `roundup(width * 10 / 8, 16)`:
- 3280 wide → 4112 bytes/line, size 10,131,968 bytes;
- 1640 wide → 2064 bytes/line, size 2,542,848 bytes.

`raw10_2png.py` unpacks RAW10, bins each 2x2 Bayer block to RGB (half
resolution) and applies a gray-world white balance.  The Bayer phase is
**RGGB**.

## Limitations

- There is **no 3A / ISP**: exposure and gain are fixed by hand
  (`exposure`, `analogue_gain`, `digital_gain` controls on the sensor
  subdev).  In a dim room the image is noisy and the white balance is a
  naive gray-world guess, so it can look green or magenta under coloured
  light.
- The scaled/ISP (VFE PIX) path is not wired; only RDI capture works.
- **Main wide (S5KHM2 / 108 MP) has no mainline driver.**  Neither does
  the macro (S5K5E9YX04) or the front (S5K3T2).  The IMX355 ultra-wide is
  the only module with an existing mainline driver.
- Image orientation/rotation and the mount matrix are not tuned.

## Useful registers/values

- Sensor stream on: `0x0100 = 1`; 4-lane mode: `0x0114 = 3`; link
  360 MHz (4-lane, 19.2 MHz MCLK).
- VFE0 RDI0 = `/dev/video0`, stride as above.
- CSID0 CSI2 RX config at VFE0 base + 0x1200 + 0x100.
