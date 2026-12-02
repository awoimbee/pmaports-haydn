# Camera bring-up — WIP notes (not published)

State on 2026-12-02, after kernel 7.3.0-r6.

## What works

- SM8350 CAMSS platform data (`CAMSS_8350`): 6 CSIPHY v1.2.3, 5 CSID
  (3 full + 2 lite), 5 VFE (3 full + 2 lite), VFE 580 using the VFE 480
  bus/top, CSID 580 using CSID gen2.
- CAMCC, both CCIs, PM8008i (camera PMIC) and the IMX355 ultra-wide all
  probe.
- `/dev/media0` exposes the full graph; sensor -> csiphy1 -> csid0 ->
  vfe0_rdi0 -> `/dev/video0` is linked by default.
- IMX355 is on **CCI1 master 1** (`i2c-6`, 0x1a), MCLK3 (gpio103), reset
  gpio117, supplies `pm8008i_l4` (avdd), `pm8350c_l10` (dvdd),
  `pm8008i_l6` (dovdd). PM8008i enable is gpio33 (must be driven high;
  without it 0x9 NAKs).
- The sensor accepts the mode and reports streaming (reg 0x0100 = 1,
  0x0101 = 0).
- `video_check_format` passes only when the v4l2 pixelformat matches the
  VFE RDI mbus code. For SRGGB10 use **`pRAA`**, not `pGAA`
  (`GB10` is not accepted).

## The crash

`VIDIOC_STREAMON` with the CSIPHY configured for the right lanes hangs the
SoC (no panic log, USB descriptor requests fail, no Wi-Fi). Two cases:

- CAMSS endpoint `data-lanes = <1 2 3 4>` (wrong: this property is 0-based
  and parsed with `csiphy->cfg.csi2`) => no data, no crash.
- CAMSS endpoint `data-lanes = <0 1>` => the PHY actually starts and the
  SoC hangs during STREAMON.

The sensor-facing endpoint keeps `data-lanes = <1 2 3 4>` (1-based);
the CSIPHY-facing (`&camss_port1`) must be `<0 1 2 3>` / `<0 1>`.

The SM8350 CSIPHY sequence is now the vendor 1.2.3 one (from
`csiphy_common_reg_1_2_3` + `csiphy_2ph_v1_2_3_reg`). The SM6350 table
was wrong for this PHY (it does not write 0x0824 = 0x72).

## IOMMU experiment that bricked the boot

Changing CAMSS `iommus` to the SM8550-style single
`<&apps_smmu 0x800 0x20>` made the next boot hang at camss probe (camss
module now matches the kernel, so it actually probes). Reverted: keep the
SM8250-style eight SID entries (0x800/0x801/0x840/0x841/0xc00/0xc01/
0xc40/0xc41, mask 0x400) until the right SM8350 mapping is known.

## Next steps

0. The first 4-lane attempt used `<1 2 3 4>` on the **CSIPHY** endpoint,
   which is parsed 0-based (`csiphy->cfg.csi2`), i.e. it selected physical
   lanes 1-4 with a u8 overflow at lane 4.  A correct 4-lane DTB is now
   built as `images/pmos/vendor_boot-4lane.img`
   (sensor `<1 2 3 4>`, CSIPHY `<0 1 2 3>`, 360 MHz).  Try that before
   concluding the sensor is 2-lane: the IMX355 module is probably 4-lane,
   and the 2-lane `<0 1>` attempt may itself be the reason the PHY wedged.
1. Get a panic log: kernel r6 has `CONFIG_MTD_BLOCK2MTD=y` and
   `CONFIG_MTD_OOPS=y`, and the bootloader cmdline already passes
   `block2mtd.block2mtd=/dev/block/sda15,2097152 mtdoops.mtddev=0`.
   After the next crash read `/dev/mtd0` (or `/dev/block/sda15`).
2. Use the oops to identify the block (CSIPHY/CSID/VFE/NoC). Suspects:
   - the SM8350 CSIPHY 1.2.3 sequence/PLL programming,
   - the VFE 580 CAMIF/RDI top differences vs 480,
   - the CSID 580 register offset/lane config.
3. Try streaming through CSID1/VFE1 or the lite path to see if the hang is
   tied to a specific instance.
4. After a working capture, fetch the module's `laneAssign` from
   `com.qti.sensormodule.haydn_ofilm_imx355_ultra.bin` (TheMuppets repo)
   to confirm lane order/count.
5. Only then wire S5KHM2 (wide) and the other sensors.

## Useful commands

```sh
media-ctl -d /dev/media0 -l '"msm_csiphy1":1->"msm_csid0":0[1],"msm_csid0":1->"msm_vfe0_rdi0":0[1]'
media-ctl -d /dev/media0 -V '"imx355 6-001a":0[fmt:SRGGB10_1X10/1640x1232],"msm_csiphy1":0[fmt:SRGGB10_1X10/1640x1232],"msm_csiphy1":1[fmt:SRGGB10_1X10/1640x1232],"msm_csid0":0[fmt:SRGGB10_1X10/1640x1232],"msm_csid0":1[fmt:SRGGB10_1X10/1640x1232],"msm_vfe0_rdi0":0[fmt:SRGGB10_1X10/1640x1232]'
v4l2-ctl -d /dev/video0 --set-fmt-video=width=1640,height=1232,pixelformat=pRAA --stream-mmap --stream-count=1 --stream-to=/tmp/frame.raw
```
