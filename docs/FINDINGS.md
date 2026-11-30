# Findings — why the mainline kernel hung (2026-11-27)

Short version: the kernel was never really "hanging at deferred probe". It was
killed by the **first read of an XPU-protected TLMM pin**, which wedges the
SM8350 NoC forever. Everything else (no USB gadget, no console handover, PMIC
reset ~6 s later) followed from that.

---

## 1. Zero output on UART: wrong earlycon name

Command line in the vendor_boot was:

```
earlycon=msm_geni_serial,0x98c000
```

* `msm_geni_serial` is the **downstream** name.
* Mainline registers the GENI early console as `qcom_geni`:

```c
OF_EARLYCON_DECLARE(qcom_geni, "qcom,geni-debug-uart",
                    qcom_geni_serial_earlycon_setup);
```

* `early_param("earlycon", ...)` only falls back to the DT `stdout-path` when
  `earlycon` has **no** value. A non-empty but unknown name returns `-ENOENT`,
  which is swallowed → no bootconsole at all. (With `CONFIG_ACPI_SPCR_TABLE=y`,
  bare `earlycon` is also a no-op for DT.)

Fix:

```
earlycon=qcom_geni,0x98c000
```

Result, immediately:

```
[    0.000000] earlycon: qcom_geni0 at MMIO 0x000000000098c000 (options '')
[    0.000000] printk: legacy bootconsole [qcom_geni0] enabled
[    0.000000] Booting Linux on physical CPU 0x0000000000 [0x412fd050]
[    0.000000] Linux version 7.2.0 ... #1-postmarketos-qcom-sm8350
```

---

## 2. The hang: XPU-protected TLMM pins

### Symptom

With `initcall_debug` + `dyndbg="file drivers/base/dd.c +p"`:

```
[   20.775040] calling  deferred_probe_initcall+0x0/0x200 @ 1
[   20.783243] platform 80900000.smem: Retrying from deferred list
[   20.839065] probe of 80900000.smem returned 0 after 34713 usecs
[   20.847479] platform f100000.pinctrl: Retrying from deferred list
[   20.856120] platform f100000.pinctrl: ... matched device with driver sm8350-tlmm
[   20.869214] platform f100000.pinctrl: ... probing driver sm8350-tlmm with device
   <never returns>
```

Adding pinctrl/gpiolib dynamic debug bracketed it exactly:

```
pinctrl core: registered pin 206 (SDC2_DATA) on f100000.pinctrl
sm8350-tlmm f100000.pinctrl: no hogs found
gpiochip_find_base_unlocked: found new base at 547
   <never returns — no device_add for the gpiochip either>
```

The only hardware access in that window is `gpiolib`'s direction sweep:

```c
for (desc_index = 0; desc_index < gc->ngpio; desc_index++) {
    ...
    if (gc->get_direction && gpiochip_line_is_valid(gc, desc_index))
        assign_bit(GPIOD_FLAG_IS_OUT, &desc->flags,
                   !gc->get_direction(gc, desc_index));
}
```

`msm_gpio_get_direction()` does `readl(pctrl->regs[0] + 0x1000 * pin + 4)`.
Reading an XPU-protected pin never completes on this SoC — documented in the
LKML thread "arm64: dts: sm8350: fix tlmm base address" (Katherine Perez /
Bjorn Andersson, Dec 2021). Bjorn's advice: mark the protected pins in
`gpio-reserved-ranges`, gpiolib then never touches them.

The same bus lockup also stops whatever pets the watchdog, so the board resets
~6 s later with `PM: Reset by PSHOLD` — which is why `panic=5` never triggered
and why hung-task detection (120 s) had no chance.

### Wrong first guess

`<44 4>` was already in the DTS. It is not the protected range: the sweep
continued past it and hung at GPIO 52. Reserving a *wrong* range does not help.

### Correct range

Upstream Xiaomi SM8350 DTS (`sm8350-xiaomi-star.dts`, Mi 11 Ultra — same vendor,
same SoC family) uses:

```dts
&tlmm {
    gpio-reserved-ranges = <52 8>;
};
```

The stock haydn DT overlay (`ovl/01.dts`, "Haydn based on Qualcomm
Technologies, Inc SM8350", extracted from `dtbo_a`) does **not** declare any
reserved range — Xiaomi keeps that list in their downstream pinctrl driver.

### Side effect that bites later

`msm_pinmux_request()` refuses pinmux for lines that are not valid:

```c
return gpiochip_line_is_valid(chip, offset) ? 0 : -EINVAL;
```

So a temporary blanket `<0 204>` (used to get past the hang for diagnosis)
makes every pinmux fail, e.g.:

```
sm8350-tlmm f100000.pinctrl: error -EINVAL: pin-18 (98c000.serial)
qcom_geni_serial 98c000.serial: error -EINVAL: Error applying setting, reverse things back
```

Only the real protected range may be reserved.

---

## 3. No `ttyMSM0`: uart2's QUP parent was disabled

`sm8350.dtsi` has `qupv3_id_0: geniqup@9c0000 { status = "disabled"; }`, and
`uart2: serial@98c000` lives inside it. With the parent disabled the uart device
is never created, so `qcom_geni_serial` never probes and the console line
`console=ttyMSM0,115200n8` does nothing.

Fix:

```dts
&qupv3_id_0 {
    status = "okay";
};
```

Result:

```
[    2.167733] printk: legacy console [ttyMSM0] enabled
```

`/sys/devices/virtual/tty/console/active` then reads `tty0 ttyMSM0`, and the
pmOS initramfs debug shell spawns a getty on both.

---

## 4. UFS "hang" was a misdiagnosis

Earlier sessions disabled `&ufs_mem_hc` / `&ufs_mem_phy` because a full DTS
"hung". That hang was fix #2. With the TLMM range corrected, UFS comes up fine:

```
[    1.832379] ufshcd-qcom 1d84000.ufshc: ufshcd_populate_vreg: Unable to find vccq2-supply regulator, assuming enabled
[    2.308013] scsi host0: ufshcd
...
[    2.912582] scsi 0:0:0:5: Direct-Access  WDC SDINFDK4-256G  1270 PQ: 0 ANSI: 6
```

`sda`…`sdf` expose the whole Android partition table (`sda1..sda34`, `sde*`,
`sdf*`).

---

## 5. USB gadget invisible on Windows

The initramfs defaults to `idVendor=0x18D1`, `idProduct=0xD001` (Google /
"Nexus 4 fastboot") with `ncm.usb0` + a CDC ACM function. Windows matched its
Android ADB INF on that VID:PID and bound **WinUSB to the class-00 parent**, so
neither the NCM interface nor the ACM interface ever got a driver — no NIC, no
COM port (`adb devices` empty as well).

Fix (test image): neutral IDs in the initramfs deviceinfo,

```
deviceinfo_usb_idVendor="0x1209"
deviceinfo_usb_idProduct="0x0001"
```

Windows then uses `usbccgp` and class-matches the children:

```
USB\VID_1209&PID_0001\POSTMARKETOS            USB composite device
USB\VID_1209&PID_0001&MI_00\...               UsbNcm Host Device   -> Ethernet 4, 172.16.42.2
USB\VID_1209&PID_0001&MI_02\...               USB serial (COM5)    -> root getty
```

The debug shell always creates the ACM function and a getty on `/dev/ttyGS0`
(plus `telnetd -b 172.16.42.1:23`), so the COM port alone is a full root shell.

Proper fix for the port: same two `deviceinfo_*` variables in the pmaports
device package (or switch `deviceinfo_usb_network_function` to `rndis.usb0`).

---

## Exact DTS delta vs. the previous "full" DTS

```dts
&tlmm {
-	gpio-reserved-ranges = <44 4>;
+	gpio-reserved-ranges = <52 8>;
};

+&qupv3_id_0 {
+	status = "okay";
+};

 &ufs_mem_hc {
-	status = "disabled";
+	status = "okay";
 	reset-gpios = <&tlmm 203 GPIO_ACTIVE_LOW>;
 	...
 };

 &ufs_mem_phy {
-	status = "disabled";
+	status = "okay";
 	...
 };
```

## Working cmdline

```
clk_ignore_unused pd_ignore_unused fw_devlink=permissive pmos.debug-shell panic=5
console=tty0 loglevel=8 ignore_loglevel console=ttyMSM0,115200n8
earlycon=qcom_geni,0x98c000
```

(`loglevel=8 ignore_loglevel` only for bring-up; drop them for production.)

---

## 6. Reboot / logging / partition map (2026-11-28)

### 6.1 The main partition table is not on `sda`

`/proc/partitions` shows several LUNs. `boot_a` is `/dev/sde12`, `vendor_boot_a`
is `/dev/sde23`; `/dev/sda11` is `misc` on the small misc/logfs/ffu LUN. `sda15`
starts with something that looks like a boot image but is the Xiaomi
devinfo/oops log area.

### 6.2 Why `boot_a` matters

With stock `boot_a` + mainline `vendor_boot_a`, a normal boot runs the *Android*
kernel (5.4) with our initramfs/DTB and hangs before anything useful - which is
why `fastboot devices` used to be empty after every reset, and why pstore stayed
empty (our kernel never ran).

Flashing our kernel to `boot_a` (done, from Linux, image pulled over the USB
network and `dd`-ed to `/dev/sde12`) makes a plain `reboot` land back in the
mainline shell in ~40 s, and makes `panic=5` a self-healing crash loop.

### 6.3 Bootloader entry cannot be triggered from software here

* BCB `bootonce-bootloader` in `misc` -> ABL ignores it, normal boot.
* `reboot bootloader` -> mainline arm64 implements no `REBOOT_BOOTLOADER` path
  (`kernel/reboot.c` has no such string, `drivers/firmware/psci` has no
  SYSTEM_RESET2 vendor reason). Qualcomm downstream patches this with a SCM call;
  mainline does not.

Kept as a known limitation: if a new kernel panics before USB comes up, the
Power+Vol-Down combo is still the only way out.

### 6.4 ramoops is not viable on this SoC

Registers fine, never retains: every reset re-runs XBL/ABL, which re-initialises
DDR. Verified empty after both a clean reboot and a panic. `watch-log.ps1`
(stream `cat /dev/kmsg` over USB into a file) is the working replacement.
