# Cameras — SoC plumbing in progress, no sensor yet

Status: **not working.** Camera flash *is* done (see the bottom of this file
and `DRIVERS-STATUS.md`).

The SoC side is being brought up now: the `camcc-sm8350` clock driver, the two
CCI controllers and the camera MCLK pin states are backported as kernel
patches `0016`–`0022` (from Vladimir Zapolskiy's November 2026 series), and
`cci0`/`cci1` are enabled in the board DTS.  CAMSS resource tables for SM8350
and the sensor drivers are still missing.

## The hardware

From the stock DT (`dump/dt/live.dts`) the phone has four camera slots:

* two CCI buses (`qcom,cci0` at 0xac4f000, `qcom,cci1` at 0xac50000), each with
  two `qcom,cam-sensor` children (`cam-sensor0..3`, on CCI master 0/1)
* CSI PHYs 0..3 (`csiphy-sd-index`), two MCLKs (`CAMIF_MCLK0/1`) and per-sensor
  reset GPIOs
* per-sensor rails from the PMICs: `cam_vio`, `cam_vdig`, `cam_vana`,
  `cam_vana1`, `cam_vaf`, `cam_v_custom1/2`, `cam_bob` (BOB), plus an
  actuator (`qcom,cam-actuator`) and EEPROM (`qcom,cam-eeprom`) per module
* the camera clock controller is `qcom,lahaina-camcc-v2` at 0xad00000
  ("lahaina" is SM8350) with its own GDSC set (bps, ife_0/1/2, ipe_0, sbi,
  titan_top)

### Sensor modules

The LineageOS device tree lists the module blobs, which identify the parts:

| module | sensor | mainline driver (7.3) |
|---|---|---|
| wide (Mi 11i / K40 Pro+) | Samsung **S5KHM2** (108 MP) | none |
| wide (K40 Pro) | Sony **IMX686** (64 MP) | none |
| ultra wide | Sony **IMX355** (8 MP) | `imx355.c` (DT probing + regulators) |
| macro | Samsung **S5K5E9YX04** (5 MP) | none |
| front | Samsung **S5K3T2** (20 MP) | none |

Our board (`haydnpro`) is the S5KHM2 variant.  The IMX355 is therefore the
only module that could be brought up with an existing mainline driver, once
CAMSS works — it still needs the PM8008 rails and the CAMSS pipeline.

## What is missing in mainline 7.3.0

| requirement | state |
|---|---|
| `camcc-sm8350` clock driver | **backported** (patches 0016–0019, pending upstream) |
| CCI nodes and camera MCLK pinctrl in `sm8350.dtsi` | **backported** (patches 0020–0022, pending upstream) |
| CAMSS resources for SM8350 | **does not exist** — `camss.c` matches msm8916 … sm8250, sm8550, sm8650, x1e80100; SM8350 is absent, so there is no CSIPHY/CSID/VFE description for it |
| sensor drivers | mainline has none for the parts in this phone (no HM2/OV13B10/… driver exists; the vendor stack is `qcom,cam-sensor` + a closed module list) |
| actuator / EEPROM / OIS | vendor-only `qcom,cam-actuator`, `qcom,cam-eeprom`, `qcom,cam-ois` bindings; mainline expects the V4L2 `video-interfaces` model with `dw9714`/`ak7375`-style drivers |

## Why it is not a weekend job

Even with a perfect device tree, the stack would not probe: CAMSS has no
resource tables for this SoC (register offsets, IRQ maps, VFE version) and
the sensors have no mainline drivers. Concretely:

1. CAMSS support for SM8350 — CSIPHY/CSID/VFE resource tables (the vendor DT
   shows 6 CSIPHY, 3 CSID + 2 lite, 3 VFE + 2 lite, Spectra 580, so the
   SM8250 VFE-480 / CSID-gen2 paths are the closest starting point),
2. V4L2 subdev drivers for each sensor (typically 500–1500 lines each), and
3. a full DT rewrite into the mainline camera binding (the vendor bindings use
   `qcom,cam-sensor` with regulator lists and CCI masters, which mainline does
   not model).

## Next steps

1. Describe the PM8008 camera LDOs and the sensor reset/MCLK lines in the
   board DTS (the vendor DTBO entry selected by `dtbo_idx=1` has the full
   map: four modules on CCI0, reset GPIOs 16/17/106/117, MCLK GPIOs 100..103).
   That is enough to power a module and read its chip ID over the CCI bus.
2. Add CAMSS resource tables for SM8350.  The vendor hardware is Spectra 580
   (6 CSIPHY, 3 CSID + 2 lite, 3 VFE + 2 lite); the existing SM8250 VFE-480
   and CSID-gen2 code is the closest starting point, and the vendor register
   offsets are in `dump/dt/live.dts`.
3. Write/port a sensor driver.  IMX355 already exists in mainline and is the
   ultra-wide module, so it is the cheapest first camera; S5KHM2/S5K5E9/S5K3T2
   need new drivers.

## Camera flash — done

The flash LED is a PM8350C flash controller, which mainline **does** support
(`drivers/leds/flash/leds-qcom-flash.c`, binding lists
`qcom,pm8350c-flash-led`).

The stock DT exposes all four channels (`qcom,flash_0`..`flash_3` /
`torch_0`..`torch_3`) and a `qcom,led_switch_0` with
`qcom,led-mask = <0x09>`, which suggests ganging - but that is **not** how this
board is wired. Driving each channel and photographing the phone with a webcam
shows that only one emitter exists, on **channel 2** (1-based `led-sources`):

```
led-sources=<1>  island mean  63  max 161  (ambient)
led-sources=<2>  island mean 195  max 255  (76k saturated pixels)  <- the LED
led-sources=<3>  island mean  51  max 144  (ambient)
led-sources=<4>  island mean  59  max 149  (ambient)
```

so the node is a single LED on channel 2:

```
&pm8350c {
	flash@ee00 {
		compatible = "qcom,pm8350c-flash-led", "qcom,spmi-flash-led";
		reg = <0xee00>;
		led-0 {
			function = LED_FUNCTION_FLASH;
			color = <LED_COLOR_ID_WHITE>;
			led-sources = <2>;
			led-max-microamp = <500000>;
			flash-max-microamp = <1500000>;
			flash-max-timeout-us = <1280000>;
		};
	};
};
```

Result on the device:

```
$ ls /sys/class/leds/
white:flash-0

$ cat /sys/class/leds/white:flash-0/{max_brightness,max_flash_brightness,max_flash_timeout}
255
1500000
1280000
```

Torch is driven through `brightness` (0..255) and the strobe through the V4L2
flash API (`flash_brightness`, `flash_timeout`, `flash_strobe`), which is what
a camera application would use. `flash_fault` stays empty after a 1 A strobe,
i.e. the controller reports no LED open/short.

### How it was verified

A laptop webcam pointed at the back of the phone; frames captured with the LED
off and on, then the camera-island region compared:

| frame | island mean | max | pixels > 200 |
|---|---|---|---|
| baseline | 61.8 | 171 | 0 |
| torch on (3 frames) | 183…195 | 255 | 63k…76k |
| torch off | 51.3 | 143 | 0 |

The capture script is `scripts/windows/webcam-shot.ps1` (WinRT `MediaCapture`),
and `scripts/windows/flash-check2.ps1` drives the torch and grabs the frames.

