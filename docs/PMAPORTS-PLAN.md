# pmaports consolidation + phosh bring-up plan

Status: packaging started, 2026-11-29. Phone disconnected.
Owner decision: rootfs goes to `userdata` (flashing still needs an explicit
go-ahead when the phone is back).

## 0. Where we are

Proven on hardware, in this exact configuration:

* mainline 7.2.0 (sm8250-mainline tree) boots from `boot_a`, username shell
  over USB ACM / NCM, full UFS partition table.
* Display: MSM DRM (DPU 7.0 + DSI 5nm + `panel-samsung-ea8079.c`), upright
  console.
* Touch: `focaltech_fts.c` (SPI11, IRQ GPIO23 edge), multitouch evdev events.
* Calibration: controller space is **16× panel pixels** (`17280x38400`);
  `focaltech,display-coords = <0 0 10800 24000>`. Confirmed by the owner
  against three 120 px markers at (540,500), (540,1200), (540,1900).
* Live images: `boot_a` = `images/boot/haydn-boot-display.img`
  (sha256 `ec9c531b…`), `vendor_boot_a` =
  `images/vendor_boot/haydn-vendor_boot-display.img` (sha256 `e8edf3e8…`),
  `dtbo_a` empty.

pmaports side (clone at `/home/arthur/code/pmaports`, pmbootstrap 3.12.1,
`device=xiaomi-haydn`, `ui=console`):

* `device/testing/linux-postmarketos-qcom-sm8350/` exists but is **stale**:
  DTS predates display/touch (569 lines, ramoops, `gpio-reserved-ranges
  <44 4>`); config lacks the panel/touch symbols; the kernel APKBUILD has
  no panel/touch driver at all.
* `device/testing/device-xiaomi-haydn/` exists; deviceinfo has header v3
  (good) but no USB ids and still carries `pmos.debug-shell` in the cmdline.
* `device/archived/linux-postmarketos-qcom-sm8350` was moved out of
  `archived/` in the working tree (delete + add). Same for
  `soc-qcom-sm8350`? No: that one is still archived and untouched.
* A console rootfs chroot from 2026-11-15 exists; boot-deploy 0.25 already
  produces header-v3 `boot.img` + `vendor_boot.img` for this device.

## 1. Source of truth

* Kernel source: `/home/arthur/code/linux-sm8250-7.2.0` (built in-tree, not
  a git repo).
* Kernel base: the exact tarball the APKBUILD already uses,
  `sm8250-7.2.0`, cached at
  `~/.local/var/pmbootstrap/cache_distfiles/linux-postmarketos-qcom-sm8350-sm8250-7.2.0.tar.gz`
  (sha512 verified against the APKBUILD).
* Packages: canonical files live in
  `/home/arthur/code/haydn-pmos/ports/{linux-postmarketos-qcom-sm8350,device-xiaomi-haydn}`
  and are symlinked into `/home/arthur/code/pmaports/device/testing/` so
  pmbootstrap sees them. They must be materialised as real directories
  (and the symlinks removed) before sending a pmaports MR.
* `haydn-pma` keeps the docs, dump, image builders and deploy tooling.

## 2. The delta that must be packaged

| # | File | Change |
|---|------|--------|
| 1 | `drivers/input/touchscreen/focaltech_fts.c` | new driver (~1.3 k lines) |
| 2 | `drivers/input/touchscreen/{Kconfig,Makefile}` | `TOUCHSCREEN_FOCALTECH_FTS` |
| 3 | `drivers/gpu/drm/panel/panel-samsung-ea8079.c` | new panel driver |
| 4 | `drivers/gpu/drm/panel/{Kconfig,Makefile}` | `DRM_PANEL_SAMSUNG_EA8079` |
| 5 | `arch/arm64/boot/dts/qcom/sm8350-xiaomi-haydn.dts` | replace with the current `-full` DTS (display+touch, gpio 52..59 reserved, no ramoops) |
| 6 | `arch/arm64/boot/dts/qcom/Makefile` | `dtb-$(CONFIG_ARCH_QCOM) += sm8350-xiaomi-haydn.dtb` (already done in `prepare()`) |
| 7 | kernel config | `DRM_PANEL_SAMSUNG_EA8079=y`, `TOUCHSCREEN_FOCALTECH_FTS=y`, `SPI_QCOM_GENI=y`, `INPUT_EVDEV=y` |
| 8 | `deviceinfo` | USB ids `0x1209:0x0001`, cmdline cleanup, rootfs partition, keep header v3 |

Drivers go in as two `git format-patch`-style patches (reviewable,
upstreamable). The DTS stays a plain `source=` file, as today: it is ours,
not upstream, and is the thing we will keep iterating on.

## 3. Step 1 — package the kernel (offline)

1. Generate patches against the pristine tarball:
   * extract the baseline copies of the four Kconfig/Makefile files from the
     cached tarball;
   * scratch git repo: commit 1 = pristine files, commit 2 = our versions
     plus the two new drivers;
   * `git format-patch` → `patches/0001-…fts.patch`,
     `patches/0002-…ea8079.patch`.
2. `linux-postmarketos-qcom-sm8350`:
   * add those two patches to `source=`, bump `pkgrel`;
   * copy the current `-full` DTS over `sm8350-xiaomi-haydn.dts`;
   * add the four config options to
     `config-postmarketos-qcom-sm8350.aarch64`;
   * refresh `sha512sums` (`abuild checksum`).
3. `device-xiaomi-haydn`:
   * `deviceinfo_header_version="3"`, `deviceinfo_append_dtb="false"`
     (already);
   * add `deviceinfo_usb_idVendor="0x1209"` /
     `deviceinfo_usb_idProduct="0x0001"` (Windows otherwise binds its
     Android ADB driver to the composite parent, see README);
   * cmdline for production:
     `clk_ignore_unused pd_ignore_unused fw_devlink=permissive panic=5
     console=ttyMSM0,115200n8 earlycon=qcom_geni,0x98c000 loglevel=4`
     — **no `pmos.debug-shell`** (it would stop at the initramfs shell
     instead of booting the rootfs);
   * `deviceinfo_flash_fastboot_partition_rootfs` set per §6;
   * keep `deviceinfo_rootfs_image_sector_size="4096"`;
   * keep the vbmeta/dtbo partition names (only used by explicit flasher
     actions; we still do not touch vbmeta).
4. Commit locally. Do not push yet.

Acceptance: `abuild checksum` clean, patches apply to a pristine extract,
`pmbootstrap kconfig check` passes, DTS compiles.

## 4. Step 2 — build and prove the pmOS boot chain (phone, no data loss)

1. `pmbootstrap build --force linux-postmarketos-qcom-sm8350`.
2. Inspect the artifacts:
   * `vmlinux` contains `FocalTech` and `EA8079` strings;
   * installed DTB has `focaltech,fts` + `samsung,ea8079` nodes and the
     corrected `display-coords`;
   * boot-deploy output is header v3, ramdisk ≈ 14 MB, DTB ≈ 80 kB.
3. `pmbootstrap install --no-image` → `boot.img` + `vendor_boot.img` in the
   chroot.
4. Flash **only** `boot_a` + `vendor_boot_a` (already approved) and boot:
   the initramfs must reach the debug shell. This proves the pmOS-generated
   images (fresh headers, mkbootimg default load addresses) are accepted by
   ABL. The working images use the same default addresses already, so this
   is expected to pass.
5. Re-flash the proven images from `images/` if anything is off.

## 5. Step 3 — rootfs + phosh (needs approval)

Partition facts (512-byte sectors):

| partition | size | contains today |
|---|---|---|
| `userdata` (`sda34`) | 236343276 ≈ **112.7 GiB** | Android user data |
| `super` (`sda29`) | 8912896 ≈ **4.25 GiB** | Android system/vendor/product |
| `boot_a` (`sde12`) | 96 MiB | our kernel |
| `vendor_boot_a` (`sde23`) | 48 MiB | our DTB + initramfs |

Options:

* **`userdata` (chosen by the owner)** — plenty of room, no
  dynamic-partition games, keeps `super` intact. Cost: wipes Android user
  data; LineageOS will no longer boot normally afterwards.
* `super` — keeps `userdata`, but destroys the LineageOS system and leaves
  only ~4 GiB; tight for phosh + apps.
* external USB-C storage — not viable until USB host/role switching works.
* postpone — do nothing destructive.

Install flow (done offline on 2026-11-29):

```sh
cd /home/arthur/code/pmbootstrap
./pmbootstrap.py config ui phosh
./pmbootstrap.py install --single-partition --password <dummy>
# -> chroot_native/home/pmos/rootfs/xiaomi-haydn.img
#    (ext4, label pmOS_root, 3 GiB, UUID in the vendor_boot cmdline)
```

The flashable set is archived in `images/pmos/` and documented in
`docs/FLASH-PHOSH.md` (pre-flight checks, both flashing paths,
verification and recovery).

Then, from Windows (explicit approval for `userdata`):

```powershell
fastboot flash userdata <xiaomi-haydn.img>   # destructive, approved target
fastboot flash boot_a <boot.img>
fastboot flash vendor_boot_a <vendor_boot.img>
fastboot reboot
```

The initramfs finds the rootfs by the `pmOS_root` label, so the partition
number does not matter. Expect phosh after ~1–2 min; SSH should be up on
`172.16.42.1` (user `user`, or `pmos` on older images).

## 6. First-boot expectations / checklist

1. Boot logo → kernel → initramfs → phosh greeter.
2. Touch a marker / unlock the screen; check `libinput debug-events` over SSH.
3. `dmesg | grep -i -E 'ea8079|focaltech|msm|dpu'`.
4. `cat /sys/class/drm/card0-*` / `modetest` to confirm the panel mode.
5. Screenshot (`grim`) over SSH to prove the compositor is drawing.
6. USB network + sshd survive a reboot.

## 7. Known gaps after the first phosh boot

* **GPU**: `&gpu` is not enabled and there is no `a660_zap.mbn` firmware
  package yet → Mesa falls back to llvmpipe (software). Phosh will run but
  be sluggish. Next win: enable `&gpu` + private firmware package.
* **Brightness**: no backlight control yet (panel driver can expose it).
* **Battery/charging**: no PMIC battery driver / pmic-glink yet; phosh will
  show no battery.
* **WiFi/BT**: PCIe0 + QCA6490 not enabled (phases 4).
* **Audio/modem**: phases 3/7.
* Rootfs image is fixed-size; grow with `resize2fs` later if needed.

## 8. Upstreaming / cleanup (after phosh works)

* Rename `sm8350-xiaomi-haydn-full.dts` → `sm8350-xiaomi-haydn.dts` in the
  kernel tree; the `-full` name is a leftover from bring-up.
* Send the DTS to `linux-arm-msm` (plus `xiaomi,haydn` in `qcom.yaml`).
* Send the two drivers as RFC patches (focaltech FTS SPI, EA8079 panel).
* pmaports MR: `device/testing/device-xiaomi-haydn` + kernel package,
  wiki page, full (non-shallow) pmaports clone, `soc-qcom-sm8350` decision
  (currently archived; generic `soc-qcom` is used instead).
* `haydn-pmos/ports/` sync from the pmaports tree, or delete it to avoid
  two sources of truth.

## 9. Gates

* Flashing `userdata` or `super` → explicit owner approval, recorded in
  `NOTES.md`.
* Never flash/erase firmware or bootloader partitions (see README).
* Keep the proven `boot`/`vendor_boot` images available for recovery.

## 10. Progress log

### 2026-11-29 (offline packaging)

* Two patches generated against the exact `sm8250-7.2.0` tarball and
  dry-run applied successfully:
  * `0001-input-focaltech-fts-add-SPI-touchscreen-driver.patch`
    (driver + Kconfig + Makefile + DT binding)
  * `0002-drm-panel-add-Samsung-EA8079-DSC-panel.patch`
    (driver + Kconfig + Makefile)
* Kernel package: patches added to `source=`, `pkgrel=1`, DTS replaced
  with the current full one, config gained the four driver options plus
  the hardening options the sm8250 port already carries
  (`SHADOW_CALL_STACK`, `CFI`, `CFI_ICALL_NORMALIZE_INTEGERS`,
  `DEBUG_INFO_BTF[_MODULES]`). `pmbootstrap kconfig check` passes
  (only "preferably m" INFO lines).
* Device package: cmdline cleaned (no `pmos.debug-shell`), neutral USB ids
  `1209:0001` added, rootfs partition `userdata` set, checksums refreshed.
* `pmbootstrap build --force linux-postmarketos-qcom-sm8350` succeeded
  (11:20–11:40). Verified on the package:
  * DTB has `focaltech,fts`, `display-coords = <0 0 10800 24000>` and
    `gpio-reserved-ranges = <52 8>`;
  * the embedded config (`CONFIG_IKCONFIG_PROC`) has all four driver
    options plus `CFI`, `SHADOW_CALL_STACK`, `DEBUG_INFO_BTF[_MODULES]`;
  * `vmlinuz` is 15.4 MB (BTF adds ~2.4 MB; `boot_a` is 96 MB).
* Device package rebuilt (`11:41`) with the new deviceinfo.
* phosh install started (`ui=phosh`, `install --single-partition`).
  `build_pkgs_on_install` was set to false for this run: the only change
  after the kernel build was the DT binding, which does not affect the
  binary.
* phosh install succeeded after zapping the stale rootfs chroot: the first
  attempt had installed `dbus 16.2-r1`, then the mirror's `dbus-x11 16.4`
  refused to coexist. The reused chroot kept the old dbus; a clean chroot
  resolved everything.
* Built image: ext4, label `pmOS_root`, 3,228,565,504 bytes (3079 MiB),
  UUID `9cdf2586-f9da-46b7-a07c-e854a0962cf7`. Verified inside: phosh at
  `/usr/libexec/phosh`, `phosh-session`, greetd unit, systemd, kernel
  modules 7.2.0.
* `vendor_boot.img` now uses the stock-style addresses
  (`kernel 0x8000`, `ramdisk 0x1000000`, `tags 0x100`, `dtb 0x1f00000`) and
  its cmdline carries `pmos_root_uuid=…`.
* Flashable files archived in `images/pmos/` (boot, vendor_boot, rootfs +
  SHA256SUMS); runbook in `docs/FLASH-PHOSH.md`:
  `boot.img` `3fee696f…`, `vendor_boot.img` `83f177b6…`,
  `xiaomi-haydn.img` `be9c29fe…`. This is the authoritative copy: the
  image inside the pmbootstrap native chroot is cleaned up by the next
  chroot rebuild.
* Kernel package rebuilt from the final patch (binding included) at
  11:47; `vmlinuz` is 15,384,386 bytes (3 bytes over the image build, i.e.
  only the embedded build timestamp differs). The archived boot images
  remain valid because the compiled sources/config are identical.
  `build_pkgs_on_install` restored to true.
