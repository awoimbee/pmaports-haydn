# Porting log

## 2026-11-15

* Host: WSL2 openSUSE Tumbleweed, x86_64. Phone on Windows USB; adb/fastboot
  driven from the Windows platform-tools install because WSL has no USB
  passthrough yet.
* Reassembled all split dump files (`scripts/reassemble.sh`): checksums OK.
* Set up pmbootstrap 3.12.1 from git, pmaports main checkout.
* Added `ports/linux-postmarketos-qcom-sm8350` based on the sm8250-mainline
  7.2.0 tree. It adds:
  * `sm8350-xiaomi-haydn.dts` (minimal phase-1 DTS: UFS, USB peripheral,
    simple-framebuffer, buttons, PM8350/8350C/PMR735A regulators, haydn PIL
    reserved-memory addresses).
  * a kernel config based on the current SM8250 pmOS config with
    `SM_GCC_8350`, `PINCTRL_SM8350`, `INTERCONNECT_QCOM_SM8350` and built-in
    USB configfs/gadget enabled.
* Added `ports/device-xiaomi-haydn` with header v2 + appended DTB, matching the
  OnePlus 9 boot format. Debug cmdline includes `pmos.debug-shell panic=5`.
* Kernel build succeeds (`logs/2026-11-15-build/build-kernel.log`).
  `pmbootstrap install --no-image` succeeds and `pmbootstrap export` produces
  a 26 MiB `boot.img`; the DTB is appended and contains the Xiaomi Mi 11i
  model/compatible.
* After `adb reboot bootloader` the phone vanished from the Windows USB bus
  (not visible in `usbipd list`, `fastboot devices`, or device manager).
  Waiting for a physical power-cycle/replug before `fastboot boot`.

## 2026-11-16 boot-format experiments (phone left in fastboot/hung)

* The v3 `mkbootimg` path in boot-deploy does **not** use
  `deviceinfo_flash_offset_*`; android-tools defaults to base `0x10000000`, so
  the generated `vendor_boot` had kernel `0x10008000`, ramdisk `0x11000000`,
  tags `0x10000100`. Stock haydn `vendor_boot_a` has kernel `0x8000`, ramdisk
  `0x1000000`, tags `0x100`, DTB `0x1f00000`. Add
  `deviceinfo_bootimg_custom_args="--base 0x0 --kernel_offset ..."` (done) so
  future generated images match the stock layout.
* `fastboot boot` with the full haydn DTB, the patched stock-like addresses,
  a gzip kernel and an uncompressed kernel all gave `Booting OKAY`, then the
  phone went black, disappeared from USB and never re-enumerated or returned to
  fastboot.
* Stock `vendor_boot_a` contains **17 generic SoC DTBs** (dtb_idx 4 = Lahaina
  V2.1, board-id 0). The Haydn hardware comes from `dtbo_a` overlay index 1
  ("Haydn based on ... SM8350", board-id 0x10008). Our vendor_boot has a single
  merged haydn DTB (also tried 17 copies, and one at index 4) with no
  equivalent to the bootloader.s base-DTB + overlay selection.
* `scripts/restore-stock.sh` restores stock `vendor_boot_a` and slot A. Run it
  after the next power-cycle to fastboot before doing anything else.
* Next debug step: decide how to match ABL's DTB/DTBO selection, or add an
  observable early console/pstore path. Do not flash `boot_a` without owner
  approval per PLAN.md.

## 2026-11-16 bootloader logfs finding (root cause of current failure)

Pulled the live `logfs` partition from Android (`/dev/block/by-name/logfs`) and
read the UEFI/ABL log. A `fastboot boot` of the mainline v3 image with the
haydn DTB and `qcom,board-id = <0 0>` produced:

```
Booting from slot (_a)
Load Image vbmeta_a ...
Load Image dtbo_a ...
Load Image vendor_boot_a ...
Memory Base Address: 0x80000000
ApplyOverlay: ufdt apply overlay failed
Error: Dtb overlay failed
```

ABL **always applies the stock `dtbo_a` overlay** to the DTB supplied in
`vendor_boot`; our merged mainline DTB is not a valid base for that downstream
overlay, so ABL aborts before loading `boot_a`. That is why the screen stays
black / the phone returns to fastboot. The same log shows a successful stock
boot as `Load Image boot_a` followed by `Apply Overlay total time: 388 ms`.

The earlier merged DTB with `qcom,board-id = <0x10008 0>` did not take this
exact path (likely no overlay match) and hung, but the overlay-compatible
board-id 0 test gives the concrete abort reason.

Logs saved in `logs/2026-11-16-bootloader/` (`logfs.img`, `logfs.txt`,
`boot-key-lines.txt`, `oops.img`).

### Next safe options (need owner approval / no manual intervention)

1. Create a **no-op/custom `dtbo_a`** that applies successfully to the mainline
   DTB, flash it, then boot the mainline `vendor_boot`. This is the clean way to
   stop ABL from applying the downstream overlay. Restore stock `dtbo_a` from
   `dump/partitions/dtbo_a.img.zst` afterwards. Flashing `dtbo_a` needs explicit
   owner approval per PLAN.md.
2. Try a **v2 boot image with the DTB inside boot.img**, which may bypass the
   vendor_boot + dtbo path. A 54 MB test image
   (`C:\Users\Arthur\haydn-boot-v2-full.img`) failed during USB transfer
   (`AdbWriteEndpointSync failed ... (31)`) before booting, so this is untested.
   A smaller gzip-kernel v2 image may transfer reliably.
3. Do not leave the phone in a state that needs a manual power cycle when the
   owner is away.

Current phone state: fastboot, stock `vendor_boot_a` restored, `boot_a` stock.
Fastboot commands stopped responding after the failed 54 MB transfer; a power
cycle/replug is needed before the next attempt.

## 2026-11-17 UART / observability status

### Key findings
- With stock `dtbo_a` present, ABL applies the downstream overlay to the
  `vendor_boot` DTB and aborts if it cannot: `ApplyOverlay: ufdt apply overlay
  failed` -> `Error: Dtb overlay failed`. The mainline DTB cannot be used as a
  base for the stock Haydn overlay.
- **Erasing `dtbo_a` is required** (same as the Xiaomi 12 / Mi 11 Lite ports).
  With `dtbo_a` erased and a mainline DTB in `vendor_boot`, ABL gets past the
  overlay and starts the kernel. The screen shows corrupted framebuffer output,
  so the kernel is running, but it hangs before userspace / USB.
- The Xiaomi 12 approach is: `fastboot erase dtbo`, `fastboot erase
  vendor_boot`, then boot a boot image containing kernel + ramdisk + DTB. A v2
  image built that way (`haydn-boot-v2-diag.img`) returned to fastboot after
  ~20 s instead of hanging. This is the most promising path.
- A diagnostic initramfs that writes `dmesg` to `pstore`/pmsg did not leave a
  readable record. The stock Android ramoops DT parser rejects the node
  (`no room for dmesg mem region (0xfffffffffffc0000...)`). Module parameters
  (`ramoops.mem_address=...`) set the values, and `/dev/pmsg0` appears, but the
  message does not survive a reboot. Pstore is therefore not usable for reading
  the mainline panic on this stock Android kernel.
- During failed boots the bootloader auto-switched to slot B and marked slot A
  unbootable. Recovered with `fastboot --set-active=a`, `fastboot reboot
  bootloader`, then flashing the full stock `vendor_boot_a`; Android boots again
  on slot A.

### Recommendation
Get **UART access**. The Xiaomi 12 wiki documents UART pads (1.8 V, TX/RX) and
the same approach should be used for haydn. With UART, set
`console=ttyMSM0,115200n8 earlycon` and the hang/panic will be visible
immediately. Without UART, the remaining option is to keep bisecting DTS
contents blind, which is very slow.

### Current phone state
- Slot A active, Android boots.
- `boot_a` stock, `vendor_boot_a` full stock, `dtbo_a` stock.
- The running Android was booted via `fastboot boot
  haydn-stock-boot-ramoops.img`; the next normal reboot is plain stock.

## 2026-11-17 confirmed Xiaomi UART command

`fastboot oem uart-enable` is implemented on haydn. The bootloader log shows:

```
Handling Cmd: oem uart-enable
Enable UART, Rebooting
```

It enables UART and immediately reboots. The likely revert command is
`fastboot oem uart-disable`. Console UART is `ttyMSM0` at 0x98c000, pins
GPIO18/GPIO19, 115200 8N1, 1.8 V. For mainline tests add:

```
console=ttyMSM0,115200n8 earlycon
```

The next step is physical access to the UART pads or USB-C SBU1/SBU2.

## 2026-11-27 SBU UART is not wired; empty DTBO works

* Schematic (`MI 11i schematic+pcb.pdf`, page 57/68) shows the debug UART is
  switched onto USB-C SBU by `S0301`, an `NLAS3257CMX2TCG`, selected by
  `SBU_UART_EN`. **S0301 is marked `_NM` (not mounted)** on the production
  board. Therefore `fastboot oem uart-enable` cannot expose UART on SBU1/SBU2,
  which explains the zero bytes seen at 115200 8N1 with a loopback-verified
  CH343 at 1.8 V VIO.
* The real UART test points are on the mainboard (schematic page 62):
  `TP7307` = `DEBUG_UART_TX`, `TP7308` = `DEBUG_UART_RX` (near series resistor
  `R7303` 1K), plus GND. `TP7301` is battery, not UART.
* Owner approved flashing a reversible DTBO. `haydn-dtbo-allnoop.img` still
  fails `ApplyOverlay: ufdt apply overlay failed`. A **valid empty DTBO**
  (header, zero entries, 24 MiB zero-filled) is accepted: ABL logs no overlay
  error and leaves fastboot, so the kernel starts.
* With the full DTS + UFS disabled + USB peripheral (`fullusb` image), and with
  the minimal DTS + USB, the phone leaves fastboot but no USB gadget appears
  and it hangs (panic=5 does not reboot it).
* Restore path used after tests: decompress `dump/partitions/{dtbo_a,
  vendor_boot_a}.img.zst`, flash both, `fastboot --set-active=a`, reboot.

## 2026-11-27 UART console works; kernel stall located

* The vendor_boot cmdline had `earlycon=msm_geni_serial,0x98c000`, which is the
  **downstream** name. Mainline registers the early console as `qcom_geni`
  (OF_EARLYCON_DECLARE(qcom_geni, "qcom,geni-debug-uart", ...)), and a
  non-empty `earlycon=` also disables the DT stdout-path fallback
  (CONFIG_ACPI_SPCR_TABLE=y makes bare `earlycon` a no-op for DT).
  Result: zero kernel output even though the kernel was booting.
* Fix: `earlycon=qcom_geni,0x98c000`. Kernel log now visible over UART
  (TP7307/R7303 -> CH343 RXD, 115200 8N1, VIO 1.8 V).
* Kernel boots to ~1.9 s, then stalls. With `initcall_debug` the last line is
  `calling deferred_probe_initcall`, then `probe of 80900000.smem returned 0`,
  then silence -> the hang is a single deferred probe that never returns.
* No `qcom_geni_serial` probe/console handover before the hang, so the real
  serial console never registers; all output is earlycon.
* Board resets ~6 s after the stall (bootloader/PMIC watchdog), too fast for
  hung-task detection.
* Note: `[Firmware Bug]: Kernel image misaligned at boot` because ABL
  gunzips the kernel to a non-2M-aligned address. Harmless so far, but an
  uncompressed Image would avoid it.
* Tools: /home/arthur/patch-vendor-cmdline.py patches the 2048-byte cmdline
  in a v3 vendor_boot in place; images: haydn-vendor_boot-v3-earlycon.img,
  -initdbg.img, -dyndbg.img.

## 2026-11-27 ROOT CAUSE: XPU-protected TLMM pins (hang) + working initramfs

* Kernel hang root cause: reading the configuration of XPU-protected TLMM
  pins never completes and wedges the NoC (documented on LKML: "arm64: dts:
  sm8350: fix tlmm base address" thread; Bjorn Andersson: mark the pins in
  `gpio-reserved-ranges`, gpiolib then skips them).
  `gpiochip_add_data()` calls `gc->get_direction()` for *every* pin, so the
  first protected pin hangs the bus before `device_add` of the gpiochip.
  haydn's stock DT does not declare them (Xiaomi hardcodes them downstream).
* Workaround used for bring-up: `&tlmm { gpio-reserved-ranges = <0 204>; };`
  (reserve all lines; pinctrl/pinmux still fully works). TODO: narrow this to
  the real protected pins.
* Second fix: `qupv3_id_0` (geniqup@9c0000, uart2's parent) is
  `status = "disabled"` in sm8350.dtsi, so `qcom_geni_serial` never probed and
  `ttyMSM0` never existed. `&qupv3_id_0 { status = "okay"; };` fixes the real
  serial console (and gives a getty in the pmOS debug shell).
* Also: the earlycon name is `qcom_geni` in mainline, not `msm_geni_serial`.
* Result: kernel boots into the pmOS initramfs debug shell; USB NCM gadget
  enumerates (VID 18D1/PID D001 default), telnetd on 172.16.42.1:23, and the
  debug shell also creates a CDC ACM gadget with a getty on /dev/ttyGS0.
* Windows problem: VID 18D1/PID D001 matches the Android ADB INF, so Windows
  binds WinUSB to the whole (class 00) device and never enumerates the
  composite interfaces. Test image workaround: set
  `deviceinfo_usb_idVendor="0x1209"`, `deviceinfo_usb_idProduct="0x0001"` in
  the initramfs deviceinfo so Windows uses usbccgp + class drivers
  (CDC ACM -> COM port, NCM -> network -> telnet 172.16.42.1).
  Proper fix for the device package: same deviceinfo vars (or RNDIS).
* Test images (Windows): haydn-vendor_boot-v3-composite-qup.img.
* Helper scripts (WSL): patch-vendor-cmdline.py, mk-vendor-full.py,
  build-dtb.sh, repack-initramfs.sh.

### 2026-11-27 (late) exact protected range + UFS re-enabled

* Upstream Xiaomi SM8350 DTS (`sm8350-xiaomi-star.dts`, Mi 11 Ultra) uses
  `gpio-reserved-ranges = <52 8>` (same as HDK/MTP). The earlier guess
  `<44 4>` was wrong: the direction sweep hung at gpio52.
* IMPORTANT: reserving a line also blocks pinmux for it
  (`msm_pinmux_request()` returns -EINVAL for invalid lines), so the
  blanket `<0 204>` workaround made `qcom_geni_serial` fail with
  `error -EINVAL: pin-18 (98c000.serial)` and `ttyMSM0` never appeared.
* Final DTS: `gpio-reserved-ranges = <52 8>` and UFS re-enabled
  (`&ufs_mem_hc`, `&ufs_mem_phy` okay) since the old "UFS hang" was the
  TLMM/XPU bug, not UFS.
* Working/verified state at this point (previous image): mainline 7.2.0 boots
  to the pmOS initramfs debug shell, root shell over USB CDC ACM (COM5),
  usb0=172.16.42.1 + telnetd, NCM NIC on Windows.
* Test images: haydn-vendor_boot-v3-composite-qup.img (verified),
  haydn-vendor_boot-v3-final.img (reserved 52 8 + UFS, to be tested).
* Next: boot final image, check /proc/partitions for UFS, then install pmOS
  rootfs (needs owner approval for userdata/super flashing) or continue with
  `pmos_continue_boot`.

### 2026-11-27 FINAL: full mainline boot with UFS + consoles

Image `haydn-vendor_boot-v3-final.img` (reserved 52 8, qupv3_id_0 + ufs
enabled, neutral USB gadget IDs) boots cleanly:
* `printk: legacy console [ttyMSM0] enabled` -> real serial console, and
  `/sys/devices/virtual/tty/console/active` = `tty0 ttyMSM0` (getty spawned).
* UFS attaches: `scsi host0: ufshcd`, WDC SDINFDK4-256G, sda..sdf with the
  full Android partition table (sda1..sda34, sde*, sdf*).
* pmOS initramfs debug shell reached; root shell over USB CDC ACM (COM5).
* usb0 = 172.16.42.1, telnetd on port 23 reachable from Windows.
* Windows: composite device 1209:0001 -> USB serial COM5 + UsbNcm NIC.
* No pmOS rootfs on the device yet (no /dev/disk/by-partlabel); next step is
  a real install (needs userdata/super flashing approval) or pmos_continue_boot
  after installation.

### 2026-11-28 Display bring-up (first light attempt)

* Root cause of the garbage screen: panel is a DSC **command mode** AMOLED
  (`K11_SDC_EA8079`); `simpledrm` cannot drive it. Filling/blanking /dev/fb0
  changed nothing (proven on hardware).
* Stock DT overlay `01.dts` (Haydn) has the full panel node; merged onto the
  stock Lahaina base DTB with fdtoverlay.
* Driver generated with `linux-mdss-dsi-panel-driver-generator`
  (msm8916-mainline), then manually completed: supplies, command-mode flags,
  DSC config, PLL/PPS handling. Upstream already has SM8350 MDSS + DPU 7.0 +
  DSI 5nm PHY + dispcc; only the panel driver was missing.
* Result of first boot with the driver: **MSM DRM works**
  - `dpu hardware revision:0x70000000`
  - `[drm] Initialized msm 1.13.0 for ae01000.display-controller`
  - `fb0: msmdrmfb frame buffer device`, `card0-DSI-1: connected`
  - `DSI PLL(0) lock failed` once during mdss probe (before any mode), harmless
  - panel backlight device created: `ae94000.dsi.0` (max 2047)
* Screen is black, not garbage any more: the driver now owns the panel.
  Suspected: init sequence ends with brightness 0x0000 and a second
  DRM-generated PPS (mostly zero rate-control fields) was sent after the
  vendor PPS.
* Fix in progress: init now sets 0x7ff brightness; drop the duplicate PPS and
  rely on the vendor PPS embedded in the init sequence (dsi->dsc still set so
  the DSI host compresses with matching params).
* Next if still black: check TE / command-mode frame commit, DSC slice
  packing, and whether lab/ibb (ELVDD/ELVSS) are still on.

### 2026-11-28 DISPLAY WORKS

Device tree + panel driver bring-up succeeded. Verified on hardware with the
webcam: the kernel log renders on the panel, upright, full width, sharp.

Kernel side (tree `/home/arthur/code/linux-sm8250-7.2.0`):
* `drivers/gpu/drm/panel/panel-samsung-ea8079.c` (new): command-mode DSC panel,
  init sequence generated from the vendor DT, vddio/vdd/avdd bulk regulators,
  DCS backlight 0..2047, 120 Hz mode, `xiaomi,k11-38-08-0a` compatible.
* Kconfig/Makefile entry `DRM_PANEL_SAMSUNG_EA8079` (built-in).
* DTS `sm8350-xiaomi-haydn-full.dts`: panel_avdd (tlmm gpio12, 5.5 V), TE mux
  gpio82 -> mdp_vsync, mdss/mdps/dsi0 (vdda pm8350_l6)/dsi0_phy (vdds
  pm8350_l5) enabled, panel node (vddio pm8350c_l12, vdd pm8350c_l13,
  reset gpio 24), simple-framebuffer disabled.
* Two fixes that mattered for first light:
  - init sequence now ends with brightness 0x7ff (was 0x0000)
  - do NOT send a second DRM-generated PPS; the vendor PPS in the init
    sequence is authoritative (`dsi->dsc` still set for DPU/DSI compression)
* Runtime evidence: `dpu hardware revision:0x70000000`,
  `[drm] Initialized msm 1.13.0`, `fb0: msmdrmfb`,
  `card0-DSI-1: connected`, DSI PLL locked at 681.89 MHz,
  dpu cmd-mode kickoff IRQs ticking.
* Note: the earlier `DSI PLL(0) lock failed` at 2.4 s is the probe-time PLL
  init before any mode is set; harmless.

Images (Windows side):
* `build/haydn-boot-display.img`      - kernel with the panel driver
* `build/haydn-vendor_boot-display-clean.img` - clean cmdline, same DTB
  (flash this one; `-dbg` variant only adds drm.debug/dyndbg spam)

Next: install a rootfs and test a real DRM session (compositor), then touch.

### 2026-11-28 REBOOT / LOGGING / BOOT_A

Goal: stop needing the key combo and stop needing the camera.

#### Partition map correction
There are several UFS LUNs. The *main* GPT is NOT on sda:

```
boot_a        /dev/sde12   (196608 sectors = 96 MiB... size reported 393216*512)
vendor_boot_a /dev/sde23
boot_b        /dev/sde37
misc          /dev/sda11   (small LUN: misc/logfs/ffu/devinfo/oops)
```

`sda15` looks like a boot image at first glance but is the Xiaomi devinfo/oops
log area ("## Index: 321 ... LOG TYPE: LAST KMSG").

#### boot_a = mainline kernel (autonomous reboot)
* Stock `boot_a` hash verified against the dump:
  `d8d22ac6de8076252c716a3099fc0bd9615b95c754da7c03e0bc17da25253128`
  (201326592 bytes, ANDROID! v3).
* Wrote `images/boot/haydn-boot-display.img` (13004800 bytes, sha256
  `659673e0905f8b4145cda5a14e42b9887e67a0ceb2733f750fd1a30037a559f1`)
  directly from Linux: image served over the USB NCM link
  (`scripts/windows/serve-file.ps1`, plain TcpListener - HttpListener needs admin),
  pulled with `wget`, `dd of=/dev/sde12 bs=512 count=25400 conv=fsync`.
  Readback hash matched before rebooting.
* Result: plain `reboot` comes back to the same Linux shell in ~40 s.
  Verified twice (clean reboot + panic).
* Panic -> `panic=5` -> auto reboot -> shell: verified with
  `echo c > /proc/sysrq-trigger`. No manual intervention.

Restore stock boot_a (needs a shell or fastboot):
`zstd -dc ~/code/haydn-pmos/dump/partitions/boot_a.img.zst` then write it back
(201326592 bytes) - or `fastboot flash boot_a` with the decompressed image.

#### misc BCB does not work for fastboot
`bootonce-bootloader` in the BCB (misc offset 0, command[32]) is ignored by this
ABL: it did a normal boot. Mainline arm64 has no `REBOOT_BOOTLOADER` /
PSCI SYSTEM_RESET2 path either (no `bootloader` string in kernel/reboot.c, nothing
in drivers/firmware/psci), so `reboot bootloader` cannot work without a
Qualcomm-specific patch. BCB command field was zeroed again; not needed any more.

#### ramoops does not survive a reset on this platform
ramoops at 0xe0000000 registers fine:

```
printk: legacy console [ramoops-1] enabled
pstore: Registered ramoops as persistent store backend
```

but `/sys/fs/pstore/` stays empty across a clean `reboot` AND across a panic.
Every reset goes back through XBL/ABL, which re-initialises DDR, so DRAM content
is gone. (The region also overlaps `cont_splash_mem`, which the bootloader
redraws.) Conclusion: ramoops is useless here; keep it or drop it, it does not
matter. Do not rely on it for post-mortem logs. (The node was subsequently removed
from the DTS and `vendor_boot_a` reflashed with the clean DTB.)

#### What to use instead: stream the log over USB
`scripts/windows/watch-log.ps1` connects to telnetd on usb0, runs
`cat /dev/kmsg` and appends to a file, flushing on every read. Whatever the phone
managed to emit before dying is on disk. Verified: it captured the panic-test
marker and the call traces; the final panic lines race the USB gadget teardown
(panic=5 resets quickly), so for early-boot hangs the CH343 UART remains the
authoritative channel.

#### Harmless warning
`[Firmware Bug]: Kernel image misaligned at boot, please fix your bootloader!`
is `_text % SZ_2M` in arch/arm64/kernel/setup.c. The address is chosen by ABL
when it decompresses the kernel, not by our boot.img layout - it cannot be fixed
from the image. Cosmetic (taints firmware workaround).

#### Result
Development loop is now fully remote:
`edit -> rebuild -> serve -> wget -> dd -> reboot -> telnet`,
no key combo, no camera, no fastboot.

#### Final state after this session (verified)

```
boot_a        /dev/sde12  <- 659673e0905f8b41...  (haydn-boot-display.img)
vendor_boot_a /dev/sde23  <- e4173de8e219f1f6...  (clean DTB, no ramoops)
dtbo_a        /dev/sde3?  <- haydn-dtbo-empty.img
```

Rebuilding the DTB from `dts/` after removing the ramoops node reproduced
`e4173de8...` **byte-for-byte** - the tree, the build and the device agree.

One-command deploy loop (new): `scripts/windows/deploy.ps1 -Kind boot|vendor_boot
-Image <img>` -> serve over usb0, wget, sha256, dd, readback sha256, reboot, wait
for the shell. Tested end-to-end on vendor_boot.

Remaining cosmetic issue: `OVERLAP DETECTED` between `memory@8f000000` and
`memory@9b800000` - pre-existing in the DTS, unrelated to this work, harmless
(both are no-map reservations and no firmware uses them).


## 2026-11-28 - touchscreen (FocalTech FT5652 over SPI) works

New driver: `drivers/input/touchscreen/focaltech_fts.c`
(`CONFIG_TOUCHSCREEN_FOCALTECH_FTS`), vendor framed SPI protocol,
CRC-16/KERMIT, 6 MHz, INT on TLMM 23, reset on 22, vdd switch on 132
(`touch_avdd`), vcc = `pm8350c_l2`.

Two config bugs first: `CONFIG_SPI_QCOM_GENI` and `CONFIG_INPUT_EVDEV`
were `=m` and the initramfs ships no modules, so nothing bound to
`a8c000.spi` and there was no `/dev/input` at all.

The real time sink was the report read. Three things looked like a dead
touch engine but were not:

1. A burst of 62/63 bytes starting at reg 0x01 comes back as all 0xff
   **with a valid CRC** - the controller refuses the wrong length. Android
   logs this exact state as `touch buff is 0xff, need recovery state`.
2. A burst starting at 0x00 returns a *different*, stable, CRC-clean
   buffer that always decodes as "0 points" and never changes with touches.
   That decoy says the chip scans but is blind.
3. The wrong-length read also never acknowledges the interrupt, so INT
   stays asserted: with `IRQ_TYPE_LEVEL_LOW` that storms at thousands of
   IRQs/s.

Fix: read exactly like the vendor - **one 90 byte burst from 0x01**
(`63 + 28 - 1`), count at buf[1] (reg 0x02), points from buf[2] (reg 0x03).
Alignment proven by reading known registers in a burst (`burst 9f 4` ->
`52 01 00 01`). IRQ switched to `IRQ_TYPE_EDGE_FALLING`, matching Android's
`msmgpio 23 Edge fts_ts`.

Verified: `/dev/input/event0` delivers `BTN_TOUCH`, `ABS_MT_TRACKING_ID`,
`ABS_MT_POSITION_X/Y`, proper release, 258 events from a short tap/drag
session; debugfs shows `pts=1` and real coordinates while dragging.

Debugfs (`/sys/kernel/debug/focaltech_fts`) now has `burst`, `wburst`,
`reset`, `powercycle` and `recover`. Trap: Ctrl-C during a write can leave
the bus mutex held - every later access blocks until reboot.

## 2026-11-29 - touch calibration signed off, packaging plan

Coordinate space was the last open item. Against three 120 px markers at
framebuffer (540,500), (540,1200), (540,1900) the first mapping reported
(705,723)/(697,1485)/(690,2216): slope ~1.25, no offset. That means the
controller reports **16x** the panel pixels (17280x38400), not the 12.8x
implied by the vendor's 8x display-coords. The DTS now uses
ocaltech,display-coords = <0 0 10800 24000> (10x panel; the driver scales
by 16/10). Owner confirmed the markers land correctly afterwards.

Touch is therefore **done**. The remaining work is packaging and a real
rootfs:

* docs/PMAPORTS-PLAN.md now records the consolidation plan: drivers as
  patches against the pristine sm8250-7.2.0 tarball, DTS as a source= file,
  four config options, deviceinfo fixes (header v3, neutral USB ids, no
  pmos.debug-shell), then boot-chain test with astboot and finally a
  phosh install.
* pmaports packages are still stale (DTS predates display/touch, config lacks
  the panel/touch symbols). Nothing in device/testing/ has been rebuilt
  since 2026-11-15.
* Rootfs target still needs an owner decision: userdata (112.7 GiB, wipes
  Android data) vs super (4.25 GiB, destroys LineageOS system).

Packaging result (same day):

* `linux-postmarketos-qcom-sm8350` r1 builds from the pristine sm8250-7.2.0
  tarball + two git-format patches (FocalTech FTS, EA8079 panel) + the
  full haydn DTS. Verified in the package: DT nodes and
  `display-coords = <0 0 10800 24000>`, embedded config with
  `TOUCHSCREEN_FOCALTECH_FTS`, `DRM_PANEL_SAMSUNG_EA8079`,
  `SPI_QCOM_GENI`, `INPUT_EVDEV`, plus CFI/SCS/BTF. `pmbootstrap kconfig
  check` passes.
* `device-xiaomi-haydn` rebuilt with neutral USB ids, the production
  cmdline (no `pmos.debug-shell`) and `userdata` as rootfs target.
* phosh rootfs install started with `--single-partition`; the result is
  the image to flash on `userdata` once the phone is back and the owner
  gives the flashing go-ahead.

phosh rootfs built (offline, same day):

* `pmbootstrap install --single-partition` with `ui=phosh` produced a
  3,228,565,504-byte ext4 image (label `pmOS_root`, UUID
  `9cdf2586-f9da-46b7-a07c-e854a0962cf7`). Inside: phosh
  (`/usr/libexec/phosh`), `phosh-session`, greetd systemd unit, systemd,
  modules 7.2.0.
* First attempt failed in apk: the reused rootfs chroot had `dbus 16.2-r1`
  installed, while the mirror's `dbus-x11 16.4` requires `dbus=16.4`.
  `pmbootstrap zap` + a clean install resolved it (the warning about local
  pmaports being older than the binary repo is just the shallow clone).
* `vendor_boot.img` came out with the stock-style load addresses
  (`0x8000`/`0x1000000`/`0x1f00000`) and the cmdline now carries
  `pmos_root_uuid=…`; nothing needs the debug shell any more.
* Flashable set copied to `images/pmos/` (boot, vendor_boot, rootfs,
  SHA256SUMS). Runbook: `docs/FLASH-PHOSH.md`.
* `build_pkgs_on_install` was set to false for the install (the only
  post-build change was the DT binding, which does not alter the binary)
  and is left false until the kernel package is rebuilt from the final
  patch.

Final state (2026-11-29 evening):

* Kernel package rebuilt from the final patch (the only difference from
  the image build is the embedded build timestamp: vmlinuz differs by 3
  bytes). `build_pkgs_on_install` restored to true.
* Archived flashable set (authoritative):
  `images/pmos/boot.img` 3fee696f…, `vendor_boot.img` 83f177b6…,
  `xiaomi-haydn.img` be9c29fe… (3,228,565,504 bytes, `pmOS_root`).
* Everything is offline-ready; the next action needs the phone:
  follow `docs/FLASH-PHOSH.md`.

## 2026-11-29 late: rebase to 7.3.0

Requested after the flash LED was confirmed.  Base was `sm8250-7.2.0`; the
fork's `7.3.0` branch head was `545d0bd620f4e989e39eb81786fa5b5176bdcfdf`
(2026-11-28) and there is no `sm8250-7.3.0` tag yet, so the package pins the
commit and uses `builddir="$srcdir/linux-$_commit"` (same as
`linux-postmarketos-gs101`).

How the rebase was done:

* pristine 7.3.0 tree imported as a git repo, then the nine patches replayed on
  top and committed with real messages (`git am` for 0001/0002, `patch -F3`
  for the plain-diff ones).  0003/0006/0007 needed offsets or fuzz; each hunk
  was re-read against the new context.
* 0006 did not compile: 7.3.0 replaced the `qcom_scm_pas_*` calls with the
  generic `qcom_pas` layer (`qcom_pas_shutdown`, `qcom_pas_metadata_release`,
  `qcom_pas_prepare_and_auth_reset`) and dropped the `mem_region` argument of
  `qcom_mdt_pas_load()`.  Patch updated accordingly.
* config: 7.3.0's kconfig stops and asks about new symbols, so the 7.2.0 config
  aborted the build with "Error in reading or end of file" and then compiled
  without generated headers.  Regenerated with `make olddefconfig` inside the
  pmbootstrap buildroot (a host-side run drops `DEBUG_INFO_BTF` because the
  host has no `pahole`).  Symbols that are new/renamed and worth knowing:
  `QCOM_PAS`/`QCOM_PAS_TEE`, `HW_RANDOM_QCOM` (was `CRYPTO_DEV_QCOM_RNG`),
  `CHARGER_QCOM_SMB2` (was `..._SMB5`), `QCOM_SOC`.  `QCOM_IPA` etc. end up
  `=m` because `QCOM_Q6V5_PAS=m` clamps the shared remoteproc/PAS helpers.
* DTS: the flash node now fills in `&pm8350c_flash` (`status = "okay"`) instead
  of adding a second `flash@ee00`; the duplicate-unit-address warning is gone.

Verification on the phone (`uname -r` = 7.3.0, slot `_a`, no `panic=`):

* display 1080x2400, backlight 80/2047, phosh running, Adreno 660 firmware
  loaded;
* touch: `FocalTech chip id 0x5652`, `input0` with abs axes;
* audio: card 0 "Xiaomi Mi 11i", 3 PCM playback + capture, 1403 mixer
  controls, CS35L41 x2, headset jack;
* Wi-Fi: `wlan0` **associated** to `SFR_4428_5GHZ` (ch 64), 11 APs in a scan;
* battery 100% charging, typec `port0`/`port0-partner`, BT `hci0`, adsp/slpi
  running, modem offline, IPA module autoloaded, NFC bound;
* flash: torch 0→255→0 on `white:flash-0`, `flash_fault` empty.

Non-regressions checked with `journalctl` against the previous 7.2.0 boots:
the `clk_core_unprepare` WARN (2/boot) and the SoundWire TX slave `-EIO` are
identical on both kernels, and 7.3.0 no longer spams "Handover signaled, but it
already happened" from `qcom_q6v5_pas`.

`pmbootstrap install` also surfaced a device-package bug: it depends on the
`mkbootimg` virtual, which in this pmaports snapshot resolves to
`mkbootimg-osm0sis`. That package installs `mkbootimg-osm0sis`, not
`mkbootimg`, and `boot-deploy` needs the modern `mkbootimg` binary for header
v3 images, so the install died in `mkinitfs`. Dependency changed to
`android-tools` (what `device-google-oriole`, header v4, uses).

## A/B slot: mark successful (qbootctl)

Follow-up to the slot flip seen earlier: the state is **not** in `misc`
(offset 2048 there is all zeros, and `misc` only holds a `boot-system0`
string). Qualcomm ABL stores active/successful/unbootable in the GPT attribute
flags of the `boot_a`/`boot_b` entries (`1<<2`, `1<<6`, `1<<7` at entry offset
48) - see the QCOM `bootctrl` HAL and the U-Boot `qcom_gpt_select_slot` patch.

`qbootctl` (Alpine `community`, also packaged as the pmOS meta
`soc-qcom-qbootctl`) reads and writes exactly those bits. On the phone:

```
$ qbootctl                 # before
Current slot: _a
SLOT _a: Active 1  Successful 0  Bootable 1
SLOT _b: Active 0  Successful 1  Bootable 1

$ qbootctl -m
SLOT _a: Marked boot successful

$ qbootctl                 # after
SLOT _a: Active 1  Successful 1  Bootable 1
```

With `successful_boot = 1` the bootloader no longer counts a retry for that
slot (AOSP/Qualcomm decrement only while it is 0), which is what stopped the
"~7 reboots and the slot flips to b" behaviour.

Wiring it into pmOS was just a missing dependency: the image installed no
`qbootctl` at all. Adding `soc-qcom-qbootctl` pulls in `qbootctl` and its
`qbootctl-systemd` subpackage (`install_if systemd`), and
`postmarketos-base-systemd`'s preset then enables `qbootctl.service`, which
runs `qbootctl -m` at `multi-user.target`. The first attempt shipped a unit
from the device package, which collided with `qbootctl-systemd`'s file - the
dependency alone is the correct fix.

Verified after a reboot: the unit ran during boot (PID 591, 22:48:55) and
`_a` stayed `Successful: 1`.

## 2026-11-30 (later) — haptics fixed, battmgr, NFC/sensors findings

### Sound / speakers: the amps are on the TERTIARY MI2S, not primary

This was the real blocker for the CS35L41 power-up.  The board file drove the
amps from `PRIMARY_MI2S_RX` (gpio125/126/128), but the stock DT connects the
two CS35L41s to the **tertiary** bus, `qcom,tert-mi2s-gpios` = gpio120 (sck,
`mi2s2_sck`), gpio121 (`mi2s2_data0`), gpio122 (ws, `mi2s2_ws`) and gpio124
(`mi2s2_data1`).  The vendor machine driver uses `TERT_TDM_RX_0` for them; the
same pins also work as a plain tertiary MI2S link.

With the link moved to `TERTIARY_MI2S_RX` (plus a `dai@20 { qcom,sd-lines }`
node, which the AFE needs or it fails with "no line is assigned"):

- the AFE port 0x14 starts,
- the CS35L41 PLL locks (`IRQ1_STATUS3` bit 1),
- `GLOBAL_EN` goes in and **PUP_DONE is reported** (`IRQ1_STATUS1` bit 24),
  which never happened on the primary bus,
- the PLL reference is programmed from SCLK (`PLL_CLK_CTRL` = 0x370,
  1.536 MHz) by the machine driver; without that the chip keeps the 32.768 kHz
  reset value and never locks.

Remaining on the speaker path: nothing functional.  Both amplifiers were
verified with a DMIC sweep (each amp muted in turn): the main amp is heard on
DMIC0 and the earpiece amp on DMIC3, and both keep `PWR_CTRL1=1` during
playback.  The earlier "the amplifier clears GLOBAL_EN by itself" observation
was a cached-regmap artefact, not the hardware.  `pm8350c_l6` (VA) is fixed at
1.8 V (it was being left at 2.96 V by the 1.8–2.96 V constraint) and
`pm8350c_l7` (VP) at 3.008 V.

### Haptics bug fixes (important)

Two real bugs were caught on hardware:

1. `nvmem_device_write()` returns the number of bytes written (1), not 0.
   `pm8350b_boost()` treated 1 as an error, so `pm8350b_start()` returned 1
   after the LRA was already playing; the FF core then never armed the stop
   path and the motor ran until the module was reloaded.
2. `input_ff_event()` calls the FF `playback` callback under
   `rcu_read_lock()`, and the callback was doing `usleep_range()` (and
   `cancel_delayed_work_sync()`), which is a sleeping-in-RCU bug.  The
   callback now only records the request under a spinlock and schedules a
   workqueue item; all register I/O happens there.

With that, a 5 s FF_RUMBLE plays for 5 s (`PTN DIRECT_PLAY` = 0xff,
`PLAY_EN`, VMAX 1650 mV), then stops at the requested length and drops
hBoost 2 s later.

### Battery `time_to_full_avg` (patch 0014)

The SM8350 ADSP answers the TTF/TTE property request (0x13) with a 132-byte
payload instead of the 12-byte `intval`.  `qcom_battmgr_sm8350_callback()`
rejected the size and, worse, `return`ed without calling
`complete(&battmgr->ack)`, so every read waited for the 5 s timeout (`-110`),
spammed the log and delayed shutdown.  The patch accepts the oversized
TTF/TTE payload and always completes the request.  The same complete-on-error
fix is applied to the sc8280xp callback paths.

### NFC

Tried the vendor's internal I2C pull-ups on gpio60/61 (the mainline pinctrl
had bias-disable); no change.  The vendor char driver's probe does a
VEN 1->0->1 reset and a chip-type probe, and falls back to firmware-download
mode (DWL pin high) when the chip does not answer.  Our chip does not ACK
I2C at 0x28 at all, so this looks like the SN100 sitting in the firmware
download/boot state: the Android HAL loads `libsn100u_fw.so` at every boot.
Mainline `nxp-nci` has no support for that handshake.  This is now the
documented blocker.

### Sensors

Installed `hexagonrpcd` + `hexagonrpcd-sdsp` and the vendor HexagonFS
(`sensors/config`, `sns_reg_config`).  The daemon opens `/dev/fastrpc-sdsp`
(after the udev rule fix) but the DSP side fails with
`Could not read from directory: Function not implemented` and the fastrpc
channel breaks.  Likely missing `dsp/sdsp` shell libraries (the vendor dump
has an empty `vendor/dsp/sdsp`; they normally live in `/vendor/lib/rfsa`)
or a protocol mismatch with hexagonrpcd 0.4.0.

### Sound/microphone root cause lead

The SM8350 ADSP rejects the AFE hardware-vote commands
(`cmd = 0x100f4 -> error 0x16`, `AFE failed to vote (3)`).  Consequently the
q6afecc clocks (`LPASS_CLK_ID_MCLK_1`, the VA/TX macro clocks) never enable.
The vendor DTS uses `qcom,audio-ref-clk` voters (`lpass_core_hw_vote`,
`lpass_audio_hw_vote`) for the same purpose; mainline 7.3.0 has no such
driver for SM8350.  This blocks both the CS35L41 PUP (needs MCLK) and the
TX/VA SoundWire clocking (microphone).  Porting that clock voting is the
next real audio step.

## 2026-11-30 - haptics, NFC, microphone, sound

### Haptics (new driver)

Wrote `drivers/input/misc/pm8350b-haptics.c` (pmaports patch 0011) from the
register map of Qualcomm's downstream qcom-hv-haptics driver.  It exposes an
input FF device (FF_RUMBLE / FF_PERIODIC / FF_CONSTANT) and uses the PM8350B
"direct play" mode.  hBoost is switched through PMK8350 SDAM (PBS trigger),
which needed `CONFIG_NVMEM_SPMI_SDAM=m`.

The driver probes, the input device is registered (`FF=104070000`), and the
register dump while an effect plays shows `HAPTICS_EN`, `PLAY_EN |
DIRECT_PLAY`, the requested VMAX and auto-resonance.  Test programs must use
`FF_RUMBLE = 0x50` (0x52 is FF_CONSTANT in the current uapi).

A first version called `input_ff_destroy()` from the driver's remove, which
crashed in `input_ff_flush` on module unload (double free of the ff device);
fixed by letting `input_unregister_device()` own the destruction.

### NFC

`neard` 0.20 from Alpine runs and enumerates `nfc0` with all protocols, so
the kernel/neard side works.  The IRQ trigger moved from level-high to
edge-rising (the vendor driver's default), which stopped a 28M-interrupt
storm.  A cold-state IRQ was latching `hard_fault` in nxp-nci and blocking
the following NCI transaction; patch 0012 clears it.  The chip still does not
ACK I2C at 0x28 even with VEN high, so NCI CORE_RESET times out.  Next
suspects: the SN100 reference clock (OnePlus uses `qcom,clk-src = "BBCLK2"`),
the CLKREQ pin (gpio63), or the 1.8 V rail.

### Microphone

VA-macro DMIC capture works at the DSP level and DAPM does enable MIC BIAS3
(reg 0x3025 goes 0x23 -> 0x63 while capturing), but the data is only the bias
transient: the mics are on the TX macro (vendor routes `TX DMIC0..5`), and
the TX path is blocked by the WCD938x TX SoundWire slave failing
`SDW_SCP_INTMASK1` with -EIO.  Added the SM8350 LPI pin 14 (third TX data
lane) and pointed swr2 at it; the failure is unchanged.

### Sound

With `qcom,sd-lines = <0>` and the MI2S pin group, PRI_MI2S playback runs
without AFE errors.  The CS35L41 amps still fail their PUP sequence
(`Enable(1) failed: -110`), so the speaker is not audibly on yet.  The elish
configuration is identical, so the remaining suspect is the missing Cirrus
DSP firmware (present in the vendor dump) or the ASP clock at PRE_PMU.

### ALSA UCM

New package `alsa-ucm-conf-xiaomi-haydn`: speaker (PRI_MI2S), headphones
(WCD938x) and VA-macro mic.  The device package depends on it and ships a
`neard.service` (Alpine's neard has no systemd unit).

Pushed: branch `xiaomi-haydn-testing` = `54b45a51` (kernel `345b19c5`),
`mr-docs` = `066014c8`.




## 2026-11-30 evening: cleanup branch, Dummy Output, microphone regression

### Branches and images

* pmaports: the cleaned-up branch is `xiaomi-haydn-cleanup-new` in
  `/home/arthur/code/pmaports` (also the Mac's `xiaomi-haydn-testing`,
  `108870a3b`).  Nothing was pushed; `xiaomi-haydn-testing` in WSL and GitHub
  (`f6a8c19f0`) are untouched.  Scratch worktrees: `/tmp/pmaports-cleanup`
  (pmaports) and `/tmp/haydn-clean` (kernel, the 15 patches as commits).
* Images installed on the phone come from `images/cleanup/`
  (`boot.img`, `vendor_boot.img`, `modules.tar.gz`; `rollback-*` = the 15:00
  build).  Installed with `scripts/phone/install-cleanup.sh`, which writes
  `vendor_boot_a`/`boot_a` by partlabel and checks the readback.
* Phone access from WSL with password auth: `/home/arthur/phone.sh run|put`
  (the Windows `phonectl.ps1` askpass hangs in a non-interactive ssh session).

### "Dummy Output"

1. The verb only routed MultiMedia1.  PulseAudio opens *all* PCMs of a
   profile before enabling devices, so the mic PCM (`hw:0,2`, MultiMedia3)
   failed with EINVAL ("no backend DAIs") and every profile was dropped.
   Fixed by routing MultiMedia3 in the verb too (r1).
2. Speaker and Headphones shared `hw:0,0`, so PulseAudio could only put them
   in two separate profiles.  Choosing "Headphones" switched to the
   `HiFi (Headphones, Mic)` profile whose only sink is the (unplugged)
   headphone port: Dummy Output, no way back from Settings.  r2 gives the
   headphones their own front end (MultiMedia2 -> RX_CODEC_DMA_RX_0, as the
   upstream QCM6490 IDP profile does), routes all three front ends in the
   verb, and uses `JackHWMute "Speaker"`.  Not verified on hardware yet: an
   automation applies it when the phone is back and rolls back to r1 if the
   speaker sink disappears (`logs/ucm-r2-apply.log`).
3. Recover the current phone by hand if needed:
   `pactl set-card-profile alsa_card.platform-sound 'HiFi (Mic, Speaker)'`.

The speaker plays the left channel only (both amps on RX slot 0).  A
per-amp left/right map was tried in the previous session and gave odd
results; left-only is the verified state.

### Microphone: all six DMICs read exact digital zero

* Every VA DMIC input (`VA DMIC MUX0` = DMIC0..5) returns 100% zero samples
  after the first ~1 ms, with or without PulseAudio, with or without playback,
  at 44.1 and 48 kHz.
* Same result on the **15:00 kernel** that recorded 457 rms on DMIC3, and
  after a boot with no saved mixer state (`alsa-restore` masked, state file
  removed; backups in `/root/asound.state.bad-*`).
* Pins are correct (`gpio6/7` = `dmic1_clk`/`dmic1_data`), VA mixer path and
  `MIC BIAS3` are up in DAPM, decimator gain is not the cause.
* The WCD938x TX SoundWire slave fails `SDW_SCP_INTMASK1` on most boots,
  also on boots where the mic used to work.
* So: not the cleanup kernel and not mixer state.  Most likely hardware: the
  phone was not even seen on USB at the start of the session and had to be
  replugged (the bottom board / mic flex may be half seated; the board was
  noted earlier as not screwed in).  Check the connector before debugging
  further.
* Do not dump every regmap in `/sys/kernel/debug/regmap`: reading the PMIC
  ones reset the phone.

## 2026-12-01 - sensors (accelerometer, gyro, light) working

Root causes found and fixed:

1. The sensor registry/config files were installed in the wrong HexagonFS
   layout.  hexagonrpcd maps a **flat** tree: `sensors/sns_reg.conf`,
   `sensors/config/`, `sensors/registry/` (contents of the persist
   `registry/registry/`).  We had `sensors/sns_reg_config` and no registry
   directory, so `SNS_REG_TASK` aborted at `sns_registry_sensor.c:154`.
2. The persist registry files are mode 0600 and were copied as
   `1000:1000`, so hexagonrpcd (user `fastrpc`) got `Permission denied` on
   every registry entry.  `chown root:fastrpc` + `chmod -R a+rX` fixes it.
3. `sns_reg.conf` asks the DSP to read six `/sys/devices/soc0` attributes.
   Mainline exposes only `family`, `machine`, `revision`, `soc_id`; the four
   platform attributes (`hw_platform`, `platform_subtype`,
   `platform_subtype_id`, `platform_version`) are missing.  The DSP then
   tries the unimplemented `sns_registry_get_property()` interface
   (`Could not find local interface sns_registry`, `Unsupported handle:
   4294967295`) and the sensor PD crashes.  Serving the values as plain
   files in `<fw_dir>/socinfo/` fixes it (soc_id 415, revision 2.1,
   hw_platform MTP, subtypes 0).

Verified after a clean reboot: `hexagonrpcd-sdsp` enabled/active, no SLPI
crash, `ssccli --sensor accelerometer` gives `Z ~ 9.35 m/s²`,
`--sensor gyroscope` gives near-zero rates, `--sensor light` gives lux, and
iio-sensor-proxy reports `HasAccelerometer=true`, `HasAmbientLight=true`.
Audio card/sink still present after the reboot.

Remaining noise: `hexagonrpcd` 0.4.0 cannot serve `sns_reg_version`,
`temp.json` or registry writes, so it logs "Tried to open ... for writing"
and the registry stays read-only; the pre-parsed registry works fine.
Gyro is only reachable through libssc/ssccli (iio-sensor-proxy has no gyro
interface).  The accelerometer mount matrix is not tuned yet.

New package: `hexagonrpcd-conf-xiaomi-haydn` (config, `-R` drop-in,
socinfo values, service enable); `device-xiaomi-haydn` depends on it.
The vendor `sensors/` files remain local (never published).

## 2026-12-01 (later) - camera SoC plumbing (camcc + CCI)

Backported the still-pending SM8350 camera clock controller series
(Vladimir Zapolskiy, v2 2026-11-07) and the CCI/camera-MCLK DT series
(v1 2026-11-04) as kernel patches 0016-0022, and enabled `cci0`/`cci1`
in the board DTS.  `CONFIG_SM_CAMCC_8350=y`.

After a clean reboot the hardware probes:

```
# clk_summary
cam_cc_cci_0_clk_src ... cci@ac4f000
cam_cc_cci_1_clk_src ... cci@ac50000
cam_cc_camnoc_axi_clk ... cci@ac4f000, cci@ac50000

# i2cdetect -l
i2c-3  i2c  Qualcomm-CCI  I2C adapter
i2c-4  i2c  Qualcomm-CCI  I2C adapter
i2c-5  i2c  Qualcomm-CCI  I2C adapter
i2c-6  i2c  Qualcomm-CCI  I2C adapter
```

`platform:ac4f000.cci` and `ac50000.cci` are bound to `i2c-qcom-cci`.
A scan of all four CCI buses is empty: the sensors are unpowered (the
PM8008 camera LDOs are not described in the mainline DTS) and their
reset/MCLK lines are not configured.  From the vendor DTBO (dtbo index 1)
the four modules are on CCI0 (two per bus), reset GPIOs 16/17/106/117 and
MCLK GPIOs 100..103; the rails come from pm8008i L1..L7 plus PM8350C BOB.

Still missing for a usable camera: CAMSS resource tables for SM8350
(Spectra 580: 6 CSIPHY, 3 CSID + 2 lite, 3 VFE + 2 lite; the SM8250
VFE-480/CSID-gen2 code is the closest), a mainline driver for each sensor,
and the mainline V4L2 DT description.

Sensors and audio were re-checked after this kernel: accelerometer, gyro,
light and the PulseAudio card/sink all still work.
## 2026-12-02 - ultra-wide camera captures raw frames

The IMX355 ultra-wide now captures 3280x2464 RAW10 frames on mainline.

What was needed:

1. PM8008i camera PMIC on i2c13 (0x8/0x9). Its enable pin gpio33 must be
   driven high via pinctrl or the regulator half at 0x9 NAKs.
2. The CSIPHY endpoint (`&camss_port1`) uses 0-based lane numbers
   (`<0 1 2 3>`); the sensor endpoint keeps `<1 2 3 4>`. This cost a lot
   of time: `<1 2 3 4>` on the CSIPHY selects the wrong lanes.
3. The SM8350 CSIPHY is v1.2.3 and needs the vendor sequence, not the
   SM6350 one (0x0824 = 0x72 is missing there).
4. CAMSS must use the SM8350 SMMU grouping
   `iommus = <&apps_smmu 0x800 0x440>`. The SM8250-style eight per-SID
   entries (mask 0x400) wedge the interconnect on the first VFE DMA and
   the phone resets; a single SMR fixes it.
5. The V4L2 pixelformat for SRGGB10 must be `pRAA` or STREAMON returns
   EPIPE in video_check_format().
6. VFE RDI frames are MIPI RAW10 packed with stride roundup(w*10/8, 16):
   3280 -> 4112 bytes/line, 1640 -> 2064.

Recipe:

  media-ctl -d /dev/media0 -l '"msm_csiphy1":1->"msm_csid0":0[1],"msm_csid0":1->"msm_vfe0_rdi0":0[1]'
  media-ctl -d /dev/media0 -V '"imx355 6-001a":0[fmt:SRGGB10_1X10/3280x2464],...'
  v4l2-ctl -d /dev/subdev --set-ctrl=exposure=1296,analogue_gain=960,digital_gain=1024
  v4l2-ctl -d /dev/video0 --set-fmt-video=width=3280,height=2464,pixelformat=pRAA \
      --stream-mmap --stream-count=1 --stream-to=/tmp/frame.raw

The raw frame is unpacked/demosaiced with scripts/wsl/raw10_2png.py.
There is no ISP/3A yet; the color cast is a gray-world AWB guess. The wide
S5KHM2, macro S5K5E9YX04 and front S5K3T2 still need drivers.

During bring-up a bad CAMSS SMMU mapping and a `iommu.passthrough=1`
experiment hung the SoC; recovery is documented in RECOVERY.md (fastboot +
scripts/windows/recover-fastboot.ps1).
