# Display: why the screen is garbage, and what it takes to fix it

## Observed

Webcam shows a blue/striped, slowly-changing pattern that is **not** our console.

Tests on the live phone (telnet shell, `172.16.42.1`):

| Test | Result |
|---|---|
| `dd if=/dev/zero of=/dev/fb0 bs=1024 count=12000` (fill framebuffer black) | no change on screen |
| `echo 1 > /sys/class/graphics/fb0/blank` | no change on screen |
| `/sys/class/graphics/fb0`: `1080,2400`, stride `4320`, 32 bpp, `simpledrmdrmfb` | kernel geometry is right |

So the kernel's framebuffer is **not scanned out at all**. The panel is showing a
frozen frame left by the bootloader (the flicker/stripes are the panel's own
PWM/self-refresh), and `simpledrm` writes go to memory that nothing reads.

## Why

The panel is `K11_SDC_EA8079_120HZ_FHD_PLUS_DSC_CMD` (ABL log):

* **DSC compressed** video stream
* **command mode** (the panel has its own GRAM and must be fed by DSI commands /
  TE-synchronised frames)

`simple-framebuffer`/`simpledrm` can only work when the bootloader leaves a
display controller scanning memory (video mode). On this panel there is no such
path, so a real DRM/KMS panel driver is required.

## What already exists upstream (this tree)

| Piece | Status |
|---|---|
| `qcom,sm8350-mdss` (MSM MDSS) | present (`msm_mdss.c`) |
| `qcom,sm8350-dpu` (DPU 7.0) | present (`dpu_7_0_sm8350.h`) |
| `qcom,sm8350-dsi-ctrl` | present (`sm8350.dtsi`) |
| `qcom,sm8350-dsi-phy-5nm` | present (`dsi_phy.c`) |
| `qcom,sm8350-dispcc` | present (`dispcc-sm8250.c`) |
| **panel driver for EA8079 / "38 08 0a"** | **missing** |

So only the panel driver + DTS plumbing is needed.

## Panel data extracted from the stock DT

Source: `dtbo_a` overlay `01.dts` ("Haydn based on Qualcomm Technologies, Inc
SM8350") merged onto the stock `Lahaina V2.1` base DTB.

```
node            qcom,mdss_dsi_k11_38_08_0a_dsc_cmd
name            "xiaomi 38 08 0a cmd mode dsc dsi panel"
mode            dsi_cmd_mode, burst_mode, 4 lanes, RGB888 (rgb_swap_rgb)
resolution      1080 x 2400 (0x438 x 0x960)
reset gpio      tlmm 24, sequence <0 10 1 10>
TE gpio         tlmm 82 (mdp_vsync)
supplies        vddio = pm8350c L12 (1.88 V), vdd = pm8350c L13 (3.0 V)
                avdd  = display_panel_avdd (gpio 12, fixed 5.5 V, boot-on)
                + lab/ibb (OLED ELVDD/ELVSS, bootloader leaves them on)
DSC             version 1.1, slice 540x8, 8 bpc, 8 bpp, block prediction on
timing@2 (120Hz) hfp 16 hbp 8 hpw 8, vfp 4 vbp 8 vpw 4, panel-clockrate 1.1 GHz
timing@0 (60Hz)  hfp 16 hbp 8 hpw 8, vfp 600 vbp 560 vpw 32
backlight       DCS (0x51), 0..2047
init sequence   ~1.5 KB, captured verbatim in the generated driver
```

## Driver skeleton generated

`linux-mdss-dsi-panel-driver-generator` (msm8916-mainline) was run on the merged
stock DTB. Output kept in `display/generated/`:

```
panel-k11-38-08-0a-dsc.c     350 lines, full init sequence, DSC struct
panel-k11-38-08-0a-dsc.dtsi  example DT node
```

The tool cannot finish DSC panels (it stops on `PICTURE_PARAMETER_SET`), so the
driver needs hand-editing, modelled on `panel-visionox-rm692e5.c` (upstream,
Xiaomi 120 Hz DSC command-mode panel):

* `dsi->lanes = 4; dsi->format = MIPI_DSI_FMT_RGB888;`
* `dsi->mode_flags = MIPI_DSI_CLOCK_NON_CONTINUOUS;` (no `MIPI_DSI_MODE_VIDEO`)
* `dsi->dsc = &ctx->dsc;` with slice 540x8, 8 bpc, 8 bpp, block pred
* `prepare()`: regulators → reset → init sequence → `drm_dsc_pps_payload_pack()`
  → `mipi_dsi_picture_parameter_set()` → `mipi_dsi_compression_mode_ext()`
* `get_modes()`: 120 Hz mode (and 60 Hz), 68 x 152 mm
* DCS backlight 0..2047

## Upstream DTS template for the same class of panel

`sm7325-nothing-spacewar.dts` (Visionox RM692E5, DSC command mode) shows the
exact shape we need — note TE is a **pinctrl state on the panel node**, not a
GPIO property:

```dts
&mdss_dsi {
	vdda-supply = <&vreg_...>;
	status = "okay";

	panel@0 {
		compatible = "visionox,rm692e5";
		reg = <0>;
		reset-gpios = <&tlmm 44 GPIO_ACTIVE_LOW>;
		vdd-supply = <&vdd_oled>;
		vddio-supply = <&vdd_io_oled>;
		pinctrl-0 = <&lcd_reset_n>, <&mdp_vsync_p>;   /* TE pin mux */
		pinctrl-names = "default";
		port {
			panel_in: endpoint { remote-endpoint = <&mdss_dsi0_out>; };
		};
	};
};

&mdss_dsi0_out {
	data-lanes = <0 1 2 3>;
	remote-endpoint = <&panel_in>;
};

&mdss_dsi_phy {
	vdds-supply = <&vreg_...>;
	status = "okay";
};
```

For haydn that means: `&mdss_dsi0` (the SM8350 DSI node is `mdss_dsi0`),
`&mdss_dsi0_out`, `&mdss_dsi0_phy` (needs `vdds-supply`), plus a TLMM state for
gpio 82 with `function = "mdp_vsync"`.

## Remaining work (in order)

1. Write `drivers/gpu/drm/panel/panel-samsung-ea8079.c` from the generated file +
   rm692e5 structure; add Kconfig/Makefile entries and
   `CONFIG_DRM_PANEL_SAMSUNG_EA8079`.
2. DTS: enable `dispcc`, `mdss`, `mdss_mdp`, `mdss_dsi0`, `mdss_dsi0_phy`;
   add a GPIO regulator for AVDD (gpio 12, 5.5 V, `regulator-boot-on`);
   add the panel node with `vddio`/`vdd`/`avdd`, reset-gpio 24, TE gpio 82,
   port/endpoint to `mdss_dsi0_out`.
3. Rebuild the kernel (same config), repackage `boot.img` (gzip Image) — the
   vendor_boot only carries DTB + initramfs, so both need rebuilding.
4. Boot and iterate: expect first bring-up issues with DSC slice config, TE
   handling in command mode, or the lab/ibb rails.

Note: `CONFIG_DRM_FBDEV_EMULATION` is needed for a text console on the new DRM
device (currently `CONFIG_DRM_MSM_KMS_FBDEV=y`, `simpledrm` provides fb0).

## Consequence

Until step 3 is done the phone has **no working display**; use the UART
(`ttyMSM0`) or the USB ACM COM port for the console.

---

## Implementation status — DONE

**The display works.** Verified on hardware (webcam close-up): the kernel log
renders on the panel, upright, full width.

* `drivers/gpu/drm/panel/panel-samsung-ea8079.c` — driver written from the
  generated code, with VDDIO/VDD/AVDD bulk regulators, command-mode DSI flags,
  DSC config (1.1, 540x8 slices, 8bpc/8bpp, block pred), DCS backlight 0..2047,
  120 Hz mode. Registered as `xiaomi,k11-38-08-0a`.
* `drivers/gpu/drm/panel/Kconfig` + `Makefile`: `CONFIG_DRM_PANEL_SAMSUNG_EA8079`.
* `arch/arm64/boot/dts/qcom/sm8350-xiaomi-haydn-full.dts`:
  * `panel_avdd` fixed regulator (TLMM gpio 12, 5.5 V, boot-on)
  * `panel_te_default` pinctrl state (gpio82 -> `mdp_vsync`)
  * `&mdss`, `&mdss_mdp`, `&mdss_dsi0` (vdda = pm8350_l6), `&mdss_dsi0_phy`
    (vdds = pm8350_l5) enabled
  * panel node with vddio = pm8350c_l12, vdd = pm8350c_l13, avdd, reset gpio 24,
    DSI0 endpoint
  * `simple-framebuffer` set to `status = "disabled"`

Two changes were decisive for first light:

1. the init sequence must end with a non-zero brightness (`0x51 = 0x7ff`);
2. do **not** send a second DRM-generated PPS — the vendor PPS already embedded
   in the init sequence is authoritative. `dsi->dsc` is still populated so the
   DPU/DSI compress with matching parameters.

Runtime evidence:

```
dpu hardware revision:0x70000000
[drm] Initialized msm 1.13.0 for ae01000.display-controller on minor 0
fb0: msmdrmfb frame buffer device
card0-DSI-1: connected
DSI PLL locked: dsi0vco_clk 681891650 Hz, dsiclk 113648609 Hz
dpu cmd-mode kickoff IRQs ticking continuously
```

(The `DSI PLL(0) lock failed` at ~2.4 s is the probe-time PLL init before a mode
is known; harmless.)

Images:
* `images/boot/haydn-boot-display.img` — kernel with the panel driver
* `images/vendor_boot/haydn-vendor_boot-display.img` — clean cmdline + new DTB

## Remaining polish

* Install a rootfs and test a real DRM/compositor session, then touch.
* Move the two deviceinfo USB-id lines and the DTS/driver changes into the
  pmaports packages.
* Startup panel brightness policy (currently full brightness from the init seq).

