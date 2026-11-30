# Touchscreen (FocalTech FT5652 over SPI)

**Status: working.** Multitouch evdev events confirmed against real fingers
(`ABS_MT_TRACKING_ID`, `ABS_MT_POSITION_X/Y`, `BTN_TOUCH`, `SYN_REPORT`).

## Hardware

Identified from the stock DT (`dump/dt/live.dts`) and the Android dump:

| Property | Value | Source |
|---|---|---|
| Controller | FocalTech **FT5652** (`chip id 0x5652`, app firmware `fw ver 0x1d`) | `logcat.txt`: `fts_get_chip_types: verify id:0x5652` |
| Bus | **SPI**, `spi@a8c000` = QUP1 SE3 (`qupv3_se11_spi`), CS0 | stock DT `spi@a8c000 { focaltech@0 { ... } }` |
| Bus clock | 6 MHz | stock DT `spi-max-frequency = <0x5b8d80>` |
| Pins | MOSI/MISO/CLK/CS = GPIO 48/49/50/51, mux `qup11` | stock DT pinctrl `qup11` |
| IRQ | TLMM **GPIO 23**, **edge falling** | stock DT `focaltech,irq-gpio = <&tlmm 0x17 0x2008>`; Android `/proc/interrupts`: `msmgpio 23 Edge fts_ts` |
| Reset | TLMM **GPIO 22** | stock DT `focaltech,reset-gpio = <&tlmm 0x16 0>` |
| `vdd` | fixed switch on TLMM **GPIO 132**, active high | stock DT `touch_avdd_vreg` (its `regulator-name` says `disp_avdd_vreg`, but only the touch node consumes it) |
| `vcc` (I/O) | `pm8350c_l2`, 1.8 V | stock DT `vcc_i2c-supply = <0x2e1>` |
| Panel | 1080x2400 | vendor DT `display-coords = <0 0 8640 19200>` (8x panel) |
| Controller space | **16x** panel = **17280 x 38400** | measured against on-screen markers (see below) |

The I2C twin of the same SE (`i2c@a8c000`) is `status = "disabled"` in the stock DT,
so there is no ambiguity about the bus.

## Why mainline had nothing

The FT5x06 family is normally I2C and mainline only has `edt-ft5x06` (I2C +
regmap). This board uses FocalTech's **own framed SPI protocol**, which that
driver cannot speak. A driver was written:

* `drivers/input/touchscreen/focaltech_fts.c` — `CONFIG_TOUCHSCREEN_FOCALTECH_FTS`
* compatible `focaltech,fts`
* binding `Documentation/devicetree/bindings/input/touchscreen/focaltech,fts.yaml`

### The SPI protocol

Every transaction:

```
[reg] [ctrl] [len_hi] [len_lo] [3 dummy] [payload ...] [crc_lo] [crc_hi]*
```

* `ctrl` bit 7 = read, bit 5 = CRC enabled (reads use `0xa0`).
* The byte clocked back where `ctrl` would be is a status byte; bits `0xa0` must be zero.
* Reads append a **CRC-16/KERMIT** (poly `0x8408`, init `0xffff`, reflected) over
  the payload, little endian. Writes use `ctrl = 0`, no CRC.
* A short `udelay(150)` after deasserting CS is required between transactions.

## The report read — the thing that cost all the time

The touch report must be fetched **exactly like the vendor driver does**:

* **one burst of 90 bytes starting at register 0x01**
  (`pnt_buf_size - 1`, where `pnt_buf_size = FTS_TOUCH_DATA_LEN (63) +
  FTS_GESTURE_DATA_LEN (28)`),
* layout in the returned buffer:

  ```
  [0]      reg 0x01  gesture / factory byte
  [1]      reg 0x02  number of touch points (low nibble)
  [2..]    reg 0x03  touch points, 6 bytes each
  ```

Three traps, all of which produced plausible-looking wrong answers:

1. **Wrong length.** Reading 62 or 63 bytes from 0x01 makes the controller
   answer **all `0xff`** — *with a valid CRC*, so the read looks successful.
   Android's own driver logs exactly this state as
   `touch buff is 0xff, need recovery state`. A short read also does **not**
   acknowledge the interrupt, so INT stays asserted.
2. **Wrong start register.** A burst from 0x00 returns a *different* buffer that
   always decodes as "0 points" and never changes with touches. It is stable,
   CRC-clean and looks like a perfectly valid empty report — this is what
   convinced us for a long time that the chip was blind.
3. **WRONG alignment cannot be blamed.** Verified with a burst of known
   registers: `burst 9f 4` returns `52 01 00 01`, exactly the values of 0x9f,
   0xa0, 0xa1, 0xa2 read individually — so bursts are 1:1 aligned, no dummy
   byte in the payload.

How to tell a live report from the decoy: write `0x00 = 0x40` (factory work
mode) and `report[0]` of a 0x00-start burst follows; the 0x01-start report keeps
its own contents. Only the 0x01-start report tracks touches.

### Point decoding (vendor exact)

```
x     = (p[4] & 0xf0) >> 4 | p[1] << 4 | (p[0] & 0x0f) << 12
y     = (p[4] & 0x0f)      | p[3] << 4 | (p[2] & 0x0f) << 12
event = p[0] >> 6          (0 = down, 1 = up, 2 = contact)
id    = p[2] >> 4
area  = p[5] >> 4
```

Coordinates are reported in a space that is **16x the panel resolution**:
**17280 x 38400** (1080x16, 2400x16). The vendor DT's
`focaltech,display-coords = <0 0 8640 19200>` is only 8x the panel, so the
driver cannot use it directly. The mainline node therefore sets it to **10x
panel** (`<0 0 10800 24000>`) and the driver scales the reported maximum by
16/10, then maps it to `touchscreen-size-x/y`.

Calibration was measured with 120 px white markers drawn at framebuffer
centres (540,500), (540,1200) and (540,1900): the first mapping (8x/10x)
reported those as (705,723)/(697,1485)/(690,2216), a slope of ~1.25 with no
offset. The 16x mapping was then confirmed by the owner against the same
markers.

## Interrupts

`IRQ_TYPE_EDGE_FALLING` on GPIO23, matching Android's own `/proc/interrupts`
(`msmgpio 23 Edge fts_ts`). Do **not** use level-low: when the controller holds
INT asserted (e.g. after a refused read) a level trigger storms at thousands of
IRQs per second and can starve the system.

## Reset / power sequence

1. `vcc` (1.8 V) on, `vdd` (GPIO132 switch) on.
2. **Do not reset at probe.** The bootloader leaves the controller running its
   application firmware; the vendor driver never resets an incell part either.
3. Read the chip id and insist on exactly `0x5652` for ~2 s — right after a
   reset the part answers `0xefef` and other junk.
4. Reset only as a fallback when the controller does not answer.
5. `monitor mode` (0x86) reads back `0x01` after a power-on/reset; writing `0x00`
   is harmless but is **not** what made touch work — the report read was.

Rails (verified live): `pm8350c_l2 state=enabled uv=1800000`,
`touch_avdd state=enabled`, `gpio132 out high`, `gpio22 out high` (reset
released), `gpio23 in high` (INT idle).

## Two config bugs that blocked it earlier

1. **`CONFIG_SPI_QCOM_GENI=m`** — the GENI SPI controller was a module and the
   initramfs ships no modules, so *nothing bound* to `a8c000.spi`.
2. **`CONFIG_INPUT_EVDEV=m`** — with no modules there was no `/dev/input` at all.

## DTS

```
&qupv3_id_1 { status = "okay"; };

&spi11 {
	status = "okay";
	pinctrl-names = "default", "sleep";
	pinctrl-0 = <&qup_spi11_default>;	/* gpio48-51, function "qup11" */
	pinctrl-1 = <&qup_spi11_sleep>;

	touchscreen@0 {
		compatible = "focaltech,fts";
		reg = <0>;
		spi-max-frequency = <6000000>;
		interrupt-parent = <&tlmm>;
		interrupts = <23 IRQ_TYPE_EDGE_FALLING>;
		reset-gpios = <&tlmm 22 GPIO_ACTIVE_LOW>;
		vdd-supply = <&touch_avdd>;		/* tlmm 132 */
		vcc-supply = <&pm8350c_l2>;
		pinctrl-names = "default";
		pinctrl-0 = <&touch_default>;		/* gpio22/23, 8 mA, no bias */
		touchscreen-size-x = <1080>;
		touchscreen-size-y = <2400>;
		focaltech,display-coords = <0 0 10800 24000>;	/* 10x panel; controller reports 16x */
	};
};
```

`touch_avdd` is a `regulator-fixed` on `<&tlmm 132 GPIO_ACTIVE_HIGH>`.
`sm8350.dtsi` has no SPI pinmux states (only I2C ones), so
`qup_spi11_default` / `qup_spi11_sleep` are defined in the board file.

## Debug interface

`/sys/kernel/debug/focaltech_fts` (0644) reports chip id, firmware, modes,
count, the last report, INT/flow counters and a register dump. Writing to it:

| Command | Effect |
|---|---|
| `burst <hex reg> <hex len>` | one burst read, shown in the next output (`burst 01 5a` = the 90 byte report) |
| `wburst <hex reg> <hex bytes...>` | multi-byte write (e.g. `wburst c1 00 03 0a 0a 0a 0a`) |
| `<hex reg> <hex val>` | single byte write |
| `reset` | pulse the reset line |
| `powercycle` | vdd/vcc off, on, reset, wait for a valid id |
| `recover` | replay the vendor's recovery writes (0x8b/0xc0/0xd0 zeroed + the 0xc1 touch-mode packet) |

**Careful:** a write that is interrupted (Ctrl-C) while the driver holds the bus
mutex can leave the mutex held, after which every debugfs access blocks. Only
a reboot clears that.

## Verified

* `focaltech_fts spi0.0: FocalTech chip id 0x5652`
* `input: FocalTech touchscreen as .../spi0.0/input/input0`, `Handlers=event0`
* Live report while dragging, e.g. `00 01 81 fe 03 12 60 80` → 1 point,
  event = contact, x ≈ 8166/17280, y ≈ 12576/38400
* Calibration confirmed by the owner with three large markers at
  (540,500), (540,1200), (540,1900): `focaltech,display-coords` is
  `<0 0 10800 24000>` and the raw space is `17280x38400`
* `/dev/input/event0` capture: `BTN_TOUCH`, `ABS_MT_TRACKING_ID`,
  `ABS_MT_POSITION_X/Y`, `ABS_MT_TOUCH_MAJOR`, `SYN_REPORT`, with proper
  release (`tracking_id = -1`)
* While idle the 0x01 report reads all `0xff` (count nibble 15) — that is
  normal for this part and matches Android; it turns into a real report on
  the first touch.

## Known limitation

The GENI SPI controller can (rarely) lose a transfer completion. `spi_sync()`
waits for ever in that case, which used to wedge the bus mutex and kill touch
until reboot. The driver now waits with a 200 ms timeout and latches the
controller as broken (`transfer timed out, disabling controller`), so the
system stays alive and only the touchscreen is lost until the next reboot.
